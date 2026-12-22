"""Build the two skinned characters, in metres. Run with Python + numpy.
No extracted assets. Bind space is +Y up, camera behind +Z, origin at the belt.
"""
from pathlib import Path
from math import sin, cos, pi, radians, exp
import struct, json
import numpy as np
from functools import lru_cache
TAU=2*pi
bones={}
parents={}
def bone(n,p,*v):
    parents[n]=p
    bones[n]=np.array(v,float)
bone("Root",None,0,0,0)
bone("Hip","Root",0,-.065,0)
bone("Waist","Hip",0,.06,0)
bone("Chest","Waist",0,.286,0)
bone("Neck","Chest",0,.515,0)
bone("Head","Neck",0,.592,0)
for side,k in [('R',1),('L',-1)]:
    def limb(n,p,x,y,z=0): bone(n+side,p+side if p not in ('Chest','Hip','Head') else p,k*x,y,z)
    limb("Collar","Chest",.052,.463,0)
    limb("Arm","Collar",.208,.457,0)
    limb("Elbow","Arm",.252,.182,-.006)
    limb("Wrist","Elbow",.277,-.063,-.013)
    limb("Silk","Elbow",.276,.085,.08)
    limb("Thigh","Hip",.082,-.074)
    limb("Knee","Thigh",.092,-.511,-.012)
    limb("Foot","Knee",.096,-.91,.014)
    for f,(z,size) in enumerate([(-.046,.07),(-.041,.093),(-.019,.098),(.005,.09),(.027,.073)]):
        for j in range(3):
            limb("D%d%d"%(f,j),"Wrist" if not j else "D%d%d"%(f,j-1),.255 if not f else .282,-(.092 if not f else .144)-size*[0,.435,.75][j],z-(j*.016 if not f else 0))
    for j in range(4):
        limb("Hem"+str(j),"Hip" if not j else "Hem"+str(j-1),.097,-.065-.211*j,.057+.035*j)
        limb("Cord"+str(j),"Head" if not j else "Cord"+str(j-1),.026,.75-.117*j,.13+.035*j)
        limb("Lock"+str(j),"Head" if not j else "Lock"+str(j-1),.073,.738-.145*j,.092+.036*j)
for j in range(6): bone('Hair'+str(j),'Hair'+str(j-1) if j else 'Head',0,.729-.135*j,.094+.033*j)
index={n:i for i,n in enumerate(bones)}
def blend(a,b,u):
    if u<=0:return a
    if u>=1:return b
    return [(a,1-u),(b,u)]
def chain(seq,y):
    for a,b in zip(seq,seq[1:]):
        if y>=bones[b][1]: return blend(a,b,(bones[a][1]-y)/(bones[a][1]-bones[b][1]))
    return seq[-1]
def torso(p):
    return chain(['Neck','Chest','Waist','Hip'],p[1] if p[1]<.286 else .286)
def belt(p):return blend('Hip','Waist',(p[1]+.08)/.19)
def hair(p):return 'Head' if p[1]>=.77 else chain(['Hair'+str(i) for i in range(6)],p[1])
def skirt(p):
    u=max(0,min(1,.5+3.6*p[0]))
    h=list()
    for s,w in [('R',u),('L',1-u)]:
        a=chain(['Hip']+['Hem'+str(i)+s for i in range(4)],min(p[1]-.027,-.066))
        if p[1]>-.15:a=blend('Hip','Hem0'+s,(.006-p[1])/.156)
        for n,m in ([(a,1)] if type(a)==str else a):
            if w*m>0:h.append((n,w*m))
    return h
# The second UV component encodes textile/metal response for the game shader.
INK='111a29'; NAVY='11263b'; JADE='23716d'; EMERALD='36aeaa'; CLOTH='154773'
GOLD='d9ad63'; LITE='ffe5a3'; BRONZE='865431'; PEARL='c2d9db'; SKIN='edb692'
HAIR='141421'; DARK='080b15'; SHINE='393444'; RED='bc2d33'
@lru_cache(None)
def color(c):
    return [(int(c[i:i+2],16)/255)**2.2 for i in (0,2,4)]
vtx=[];tris=[];patches=[]
def point(p,c,b,t=0,sh=1.):
    if callable(b):b=b(p)
    if isinstance(b,str):b=[(b,1.)]
    j=[0]*4;w=[0.]*4
    for i,(a,z) in enumerate(b):j[i]=index[a];w[i]=z
    assert abs(sum(w)-1)<.0001
    vtx.append([*p,*[min(1.,u*sh) for u in color(c)],p[1],float(t),*j,*w])
def grid(f,n,m,c,b,t=0,wrap=False,shade=None):
    if t in (1,3,4,6,7,8,9,10,11,12) and wrap:
        wrap=False
    base=len(vtx)
    stride=n if wrap else n+1
    patches.append((base,m+1,stride))
    for j in range(m+1):
        for i in range(stride):
            u,v=i/n,j/m
            p=f(u,v)
            point(p,c(u,v) if callable(c) else c,b,t,shade(u,v) if shade else 1.)
            vtx[-1].extend([u,v])
            if j<m and i<n:
                l=base+j*stride+i;r=base+j*stride+(i+1)%stride
                tris.extend([(l,l+stride,r),(l+stride,r+stride,r)])
def lat(rows,c,b,t=0,n=28,fold=0,phase=0):
    # rows: y, radius_x, radius_z, center_x, center_z
    def skin(u,v):
        y,rx,rz,x,z=rows[round(v*(len(rows)-1))]
        a=u*TAU
        q=1+fold*(sin(a*9+v*2+phase)+.51*cos(a*15-3*v))
        return (x+rx*q*sin(a),y,z+rz*q*cos(a))
    grid(skin,n,len(rows)-1,c,b,t,True,lambda u,v: .88+.12*cos(TAU*u*2)+fold*3*sin(9*TAU*u+v*2))
def oval(p,r,c,b,t=0,n=16,m=9):
    x,y,z=p;rx,ry,rz=r
    lat([(y+ry*cos(j*pi/m),rx*sin(j*pi/m),rz*sin(j*pi/m),x,z) for j in range(m+1)],c,b,t,n)
def sweep(path,r,c,b,t=2,n=6,flat=1):
    P=np.array(path,float)
    A=np.gradient(P,axis=0)
    A/=np.maximum(1e-8,np.linalg.norm(A,axis=1,keepdims=True))
    N=np.cross(A,[0,0,1.] if abs(A[0,2])<.88 else [1.,0.,0.])
    for i in range(len(A)):
        if i:N[i]=N[i-1]-A[i]*np.dot(A[i],N[i-1])
        N[i]/=max(1.e-9,np.linalg.norm(N[i]))
    B=np.cross(A,N)
    def skin(u,v):
        j=round(v*(len(P)-1))
        d=r(v) if callable(r) else r
        return P[j]+d*(N[j]*cos(TAU*u)+B[j]*sin(TAU*u)*flat)
    grid(skin,n,len(P)-1,c,b,t,True)
def curve(path,r,c,b,t=2,n=6,flat=1,res=11):
    pts=np.array(path)
    arr=[]
    for u in np.linspace(0,1,res):
        a=pts
        while len(a)>1:a=a[:-1]*(1-u)+a[1:]*u
        arr.append(a[0])
    sweep(arr,r,c,b,t,n,flat)
def body(armor):
    blue='25403f' if armor else CLOTH
    cloth='1b3035' if armor else NAVY
    lat([(.556,.066,.07,0,0),(.506,.15,.092,0,0),(.464,.218,.10,0,0),(.395,.211,.123,0,-.01),(.31,.193,.121,0,0),(.19,.163,.099,0,0),(.113,.133,.09,0,0),(.044,.139,.096,0,0),(-.09,.164,.102,0,0),(-.196,.17,.139,0,0)],blue,torso,1,44,.024)
    lat([(.632,.048,.048,0,-.002),(.578,.046,.051,0,-.006),(.51,.056,.06,0,0),(.48,.085,.07,0,0)],'c19581','Neck',5)
    # Crossed lapels taper into the waist. Preserve the stand collar at the back.
    for k in [1,-1]:
        for j,c in enumerate(['d3dadd','162231','8faeb4','243f49',GOLD]):
            def lapel(u,v):
                w=[.031,.037,.018,.014,.003][j]
                offset=[.0,.029,.062,.079,.093][j]
                return (k*((.042+offset+w*u)*(1-.33*v)-.174*v),.56-.254*v-.29*(offset+w*u),-.075-.084*sin(v*1.96)-.009*j*.21+.006*k)
            grid(lapel,2,16,c,torso,2 if j==4 else 1)
    for j,c in enumerate([PEARL,INK,JADE,NAVY]):
        lat([(.566-.013*j,.074+.008*j,.074+.008*j,0,0),(.5-.015*j,.083+.012*j,.078+.009*j,0,0)],c,'Chest',1)
    lat([(.534,.101,.086,0,0),(.525,.108,.091,0,0)],GOLD,'Chest',2)
    for s,k in [('R',1),('L',-1)]:
        def leg(p):return chain(['Thigh'+s,'Knee'+s,'Foot'+s],p[1])
        lat([(-.12,.094,.087,k*.077,0),(-.34,.083,.09,k*.09,0),(-.5,.062,.077,k*.092,0),(-.547,.072,.07,k*.092,0),(-.908,.043,.05,k*.096,.014)],INK,leg,1)
        lat([(-.575,.073,.078,k*.092,0),(-.68,.066,.074,k*.094,0),(-.85,.045,.06,k*.096,0),(-.95,.046,.055,k*.096,0)],'1d1c24',leg,3)
        for q in [-.605,-.627,-.839]:
            lat([(q-d,.075+(q+.6)*.105,.081+(q+.6)*.082,k*.094,0) for d in (0,.01)],GOLD,leg,2)
        lat([(-.873,.042,.063,k*.096,.005),(-.941,.053,.117,k*.096,-.044),(-.966,.055,.132,k*.096,-.06),(-.989,.052,.13,k*.096,-.06)],INK,'Foot'+s,3)
        lat([(-.966,.056,.133,k*.096,-.06),(-.982,.055,.133,k*.096,-.06)],BRONZE,'Foot'+s,2)
        for j,c in enumerate([INK,PEARL,blue,GOLD]):
            path=[(k*(.065+.019*j),.552,-.034),(k*(.082+.027*j),.487,-.119),(k*.03,.37,-.156),(-k*.118,.108,-.065)]
            curve(path,[.044,.022,.014,.004][j],c,torso,2 if j==3 else 1,8,.35)
        for j in range(4):
            path=[(k*(.17+.012*j),.45,.054),(k*(.2+.01*j),.29,.102),(k*.084,.16,.138),(k*(.035+.017*j),.072,.091)]
            curve(path,[.034,.018,.011,.004][j],[INK,JADE,'39858b',GOLD][j],torso,2 if j==3 else 1,8,.32)
    for k in [-1,1]:
        for z in [-1,1]:
            for j in range(3):
                x=k*(.099+.014*j)
                curve([(x,.521,z*.06),(k*(.168+.02*j),.401,z*.118),(k*(.112+.029*j),.253,z*.122),(k*(.02+j*.014),.094,z*.109)], [.016,.007,.004][j], ['254e5a',GOLD,LITE][j],torso,1 if not j else 2,8,.47)
        for j in range(3):
            curve([(0,.165+.05*j,.111),(.028*k,.19+.05*j,.152),(.126*k,.241+.05*j,.122),(.132*k,.311+.05*j,.096)],lambda v:.001+.004*sin(pi*v),GOLD,torso,2)
        curve([(0,.199,.126),(.121*k,.315,.142),(.032*k,.406,.14),(0,.465,.113)],.004,GOLD,torso)
        curve([(0,.294,.142),(.048*k,.345,.129),(.052*k,.395,.14),(0,.344,.137)],.004,LITE,torso)
    for c,d in [(GOLD,0),('115e63',.007),(EMERALD,.012)]:
        oval((0,.36,.133+d),(.025-d,.041-d,.011),c,torso,2 if not d else 3,14,9)
    if armor:
        for i in range(4):
            y=.355-i*.063
            lat([(y+.05,.213-i*.014,.144-i*.007,0,0),(y,.213-i*.014,.145-i*.007,0,0),(y-.018,.19-i*.012,.13-i*.007,0,0)],'394041',torso,3)
            lat([(y,.214-i*.014,.146-i*.007,0,0),(y-.008,.206-i*.014,.142-i*.007,0,0)],GOLD,torso,2)
    for y,h,rx,rz,c in [(.109,.115,.157,.114,INK),(.11,.011,.16,.117,GOLD),(.09,.018,.161,.117,BRONZE),(.063,.04,.16,.117,'183537'),(.02,.014,.166,.119,GOLD)]:
        lat([(y,rx,rz,0,0),(y-h,rx+.002,rz+.002,0,0)],c,belt,2 if c!=INK else 3)
    for i in range(14):
        a=i*TAU/14
        pos=(.16*sin(a),.055,.114*cos(a))
        oval(pos,(.019,.027,.015),GOLD,belt,2,9,5)
        oval((pos[0]*1.06,.055,pos[2]*1.08),(.01,.018,.011),JADE,belt,3,8,5)

def train(armor):
    lat([(.028,.159,.108,0,0),(-.135,.202,.148,0,0),(-.33,.209,.168,0,.014),(-.56,.224,.192,0,.049),(-.815,.243,.229,0,.093)],'20242d' if armor else '213952',skirt,1,64,.044)
    for k in [-1,1]:
        def panel(u,v,d=0):
            a=(u*2.64+.05+v*.1)*k
            wave=.018*(.15+v)*sin(21*u+5*v)+.006*cos(36*u+v*3)
            return ((.165+.14*v**.65+wave+d)*sin(a),
                    .008-v*(.921-.12*u+.029*sin(u*8)),
                    (.128+.14*v**.52+wave+d)*cos(a)+.197*v*v)
        grid(panel,32,23,lambda u,v: ('213134' if armor else '143253') if u>.05 else '276665',skirt,11,False,lambda u,v:.88+.17*cos(u*22+v*5)+.13*sin(u*39+v*4))
        for u in [0,.045,.95,.987]:
            sweep([panel(u,v,.003) for v in np.linspace(0,1,21)],.0037 if u==0 else .0024,GOLD,skirt)
        for j in range(4):
            sweep([panel(u,.995-.012*j+.005*sin(31*u+j),.004) for u in np.linspace(.01,.99,51)],.005 if j==1 else .002,[BRONZE,GOLD,PEARL,GOLD][j],skirt,2,4)
        for j in range(8):
            u=.052+.112*j
            for r in [-1,1]:
                path=[panel(u+.035+.04*r*sin(a*6)*a,.91-.044*cos(5*a)*a-.057*a*a,.005) for a in np.linspace(0,1,14)]
                sweep(path,lambda v:.001+.002*sin(pi*v),GOLD if j%2 else '84b3a4',skirt,2,4)
        def sash(u,v):
            x=k*(.077+.026*v+.116*v*v+.092*(u-.5))
            return x,.019-v*(.848+.13*u),.135+.19*v**.48+.256*v*v+.014*sin(v*10+u)
        grid(sash,6,22,'204752' if armor else '175165',skirt,10)
        for u in [0,1]:
            sweep([sash(u,v) for v in np.linspace(0,1,22)],.0028,LITE,skirt,2,4)
        for i in range(4):
            curve([(k*.121,.043,-.086),(k*.16,-.107,-.164),(k*.145+i*.003,-.21,-.147),(k*.211,-.34-i*.016,-.057)],.004,RED if i else LITE,skirt,1)
        oval((k*.138,-.069,-.137),(.022,.037,.013),EMERALD,skirt,3)
def arms(k,s,armor,robe=None):
    a='Arm'+s;e='Elbow'+s;h='Wrist'+s;cl='Collar'+s
    def bind(p):
        y=p[1]
        if y>.31:return blend(a,cl,(y-.412)/.15)
        if y>.078:return blend(e,a,(y-.098)/.167)
        return blend(h,e,(y+.087)/.086)
    def silk(p):
        if p[1]>.168:return bind(p)
        if robe:
            # The near lip follows the wrist. Only the train has a free hinge.
            drop=min(1.,max(0.,(.173-p[1])/.178))
            loose=min(1.,max(0.,(p[2]-.012)*4.95))*drop
            return blend(e,'Silk'+s,loose*.74)
        return blend(e,'Silk'+s,min((p[2]+.02)*6,(.167-p[1])*5.8))
    def plate(p):
        return blend(cl,a,min((abs(p[0])-.17)*6.3,(.54-p[1])*4.3))
    oval((.212*k,.43,0),(.082,.095,.096),INK,bind,1)
    lat([(.476,.072,.08,.21*k,0),(.363,.08,.087,.22*k,0),(.238,.071,.076,.247*k,0),(.182,.059,.068,.252*k,-.007),(.128,.063,.065,.262*k,-.01),(.044,.04,.049,.268*k,-.012),(-.073,.032,.035,.277*k,-.013)],'273233' if armor else '204d71',bind,9 if armor else 1,32,.042)
    if not armor:
        start_cuff=len(vtx)
        def bell(u,v,d=0):
            a=u*TAU
            trail=(.5+.5*cos(a))**1.5
            fold=.006*sin(a*7+v*5)+.005*cos(4*a-v*4)
            if robe:
                long=getattr(robe,"elder",False)
                # Pull back at the thumb and taper on the inside of the arm.
                scallop=(.009*cos(a*5)+.024*max(0.,-cos(a))) * v**2
                puff=.084+(.033 if long else .022)*v+fold+d
                span=.098+(.092 if long else .073)*v**1.48+fold+d
                return (k*(.241+.038*v+puff*sin(a)),.266-v*(.307+(.134 if long else .112)*trail)+scallop,span*cos(a)+v*(.105 if long else .082))
            return (k*(.24+.034*v+(.077+.022*v+fold+d)*sin(a)),.258-v*(.297+.112*trail)+.008*v*sin(a*4),(.084+.082*v**1.7+fold+d)*cos(a)+v*.081)
        grid(bell,42,18,'194d71',silk,12,True,lambda u,v: .85+.18*cos(u*TAU*7+v*5))
        for i,(v,w,c) in enumerate([(.88,.099,INK),(.947,.053,PEARL),(.882,.009,GOLD),(.933,.008,GOLD)]):
            grid(lambda a,b:bell(a,v+b*w,.002+i*.0008),42,2,c,silk,2 if c==GOLD else 1,True)
        for i in range(3):
            sweep([bell(u,.134+.019*i+.013*cos(TAU*u*2),.003) for u in np.linspace(0,1,44)],.002 if i!=1 else .004,GOLD if i==1 else JADE,silk,2,4)
        for j in range(2):
            sweep([bell(u,.834+.02*sin(10*TAU*u)+j*.021,.004) for u in np.linspace(0,1,94)],.0024,'589baf',silk,1,4)
        if robe:
            # Cuff lining and gold piping must share the same collision group.
            grid(lambda u,v:bell(u,.69+v*.31,-.0055),42,7,'302531' if not robe.elder else '362818',silk,1,True)
            sweep([bell(u,.996,.002) for u in np.linspace(0,1,96)],.0031,GOLD,silk,2,5)
            for row in vtx[start_cuff:]:row[7]+=.15625*k
    else:
        lat([(.165,.067,.067,.255*k,-.006),(.11,.069,.07,.26*k,-.007),(.008,.054,.058,.27*k,-.013),(-.058,.041,.047,.277*k,-.013)],'474441',bind,3)
        for i in range(5):
            y=.156-i*.05
            lat([(y-d,.073-.006*i,.074-.006*i,(.255+.005*i)*k,-.012) for d in (0,.014)],GOLD,bind,2)
    if robe:robe(k,s,plate,bind)
    # Overlapping carved pauldrons. The scapula drives the upper portion.
    def shell(u,v,d=0):
        q=u*2-1
        return (k*(.081+.224*v+.021*sin(pi*v)+.027*abs(q)-.013*q*q+.024*armor*v),
                .553-.052*v+.022*v**6-.136*q*q+.017*sin(v*pi)+d*(1-abs(q)),
                (.134+.015*v+d)*q)
    if not robe:
        for j in range(3):
            oval((k*(.222+.005*j),.424-.026*j,0),(.105,.06,.111-j*.003),'17242e',plate,9)
            sweep([(k*(.217+.104*sin(q)),.394-j*.027+.012*cos(q*3),.111*cos(q)) for q in np.linspace(-.24,pi+.24,20)],.004,BRONZE if j else GOLD,plate)
        grid(shell,30,15,lambda u,v: ('435453' if armor else '185765') if .07<v<.92 else '836846',plate,8)
        for u in [0,1]:
            for i in range(3):
                sweep([shell(abs(u-i*.019),v,.004) for v in np.linspace(0,1,17)],[.006,.003,.003][i],[GOLD,LITE,BRONZE][i],plate)
        for v in [0,.062,.91,1]:
            sweep([shell(u,v,.004) for u in np.linspace(0,1,31)],.006 if v==1 else .0035,GOLD,plate)
        for j in range(2):
            path=[]
            for a0 in np.linspace(.0,1,23):
                q=a0*2-1
                top=shell(a0,1)
                path.append((top[0]-.002*k,top[1]-.014*(1-abs(q))-.014*j,top[2]*.967))
            sweep(path,.013 if not j else .004,'123a4c' if not j else GOLD,plate,2,7)
        for d in [1,-1]:
            # Paired tapering flames framing each shoulder in damascened gold.
            for j in range(3):
                path=[shell(.5+d*(.08+.067*j+.219*sin(t*pi*.75)),.11+.755*t-.069*j,.011) for t in np.linspace(0.,1.,25)]
                sweep(path,lambda u:.0011+.0036*(sin(pi*u)**.66),GOLD if j!=1 else 'b99457',plate,2,5)
            for i in range(3):
                path=[]
                for a0 in np.linspace(0,1,25):
                    ang=a0*6.18
                    u=.5+d*(.27+.104*a0*sin(ang)-.018*i)
                    v=.746-.233*i+.186*a0*cos(ang)
                    path.append(shell(u,v,.009))
                sweep(path,lambda v:.002+.005*sin(v*pi),LITE if i==0 else GOLD,plate,2,6)
            for j in range(9):
                oval(shell(.5+d*.455,.1+j*.098,.007),(.0048,.006,.005),LITE,plate,2,7,4)
        if armor:
            for j in range(3):
                curve([(k*.167,.421,.118),(k*.292,.435,.174),(k*.356,.515-j*.052,.146),(k*(.366-.009*j),.576-.069*j,.053)],lambda v:.003+.032*sin(v*pi),GOLD,plate,2,9)
    lat([(-.029,.039,.047,k*.275,-.012),(-.066,.031,.039,k*.277,-.013),(-.077,.032,.04,k*.277,-.013)],JADE,h,1)
    lat([(-.06,.034,.042,k*.277,-.013),(-.07,.033,.042,k*.277,-.013)],GOLD,h,2)
    # Metacarpus, thumb web and articulated phalanges
    lat([(-.046,.027,.03,.276*k,-.014),(-.083,.021,.033,.278*k,-.01),(-.115,.022,.045,.279*k,-.008),(-.146,.016,.045,.282*k,-.009),(-.154,.01,.04,.282*k,-.009)],SKIN,h,5,18)
    oval((k*.262,-.107,-.037),(.018,.029,.018),SKIN,h,5,12,7)
    for f in range(5):
        names=['D%d%d%s'%(f,i,s) for i in range(3)]
        a0,a1,a2=[bones[n] for n in names]
        a3=a2+(a2-a1)*.8
        path=[a0+(a0-a1)*.12,a0,(a0+a1)*.5,a1,(a1+a2)*.5,a2,a2*.29+a3*.71,a3]
        def digit(p):
            if p[1]>a0[1]:return blend(h,names[0],.42)
            if p[1]>a1[1]+.009:return names[0]
            if p[1]>a1[1]-.008:return blend(names[0],names[1],.54)
            return blend(names[1],names[2],(a2[1]+.011-p[1])/.02)
        sweep(path,lambda v:(.012 if f==0 else .0106 if f!=4 else .0093)*(1-.24*v-.69*v**12),SKIN,digit,5,9)
        oval(a3*.74+a2*.26+[k*.006,0,0],(.0028,.006,.0058),'fbe1c1',names[-1],5,8,4)

def head():
    from visage import create
    h='Head'
    create(grid,vtx,oval,curve)
    lat([(.851,.001,.001,0,.017),(.846,.039,.05,0,.014),(.826,.077,.084,0,.013),(.789,.096,.112,0,.008),(.765,.101,.115,0,.01),(.745,.101,.097,0,.024),(.723,.097,.071,0,.048),(.632,.078,.058,0,.062),(.582,.058,.045,0,.078)],HAIR,h,4,48,.011)
    for k in [-1,1]:
        for j in range(13):
            t=j/12
            curve([(k*.009,.84-t*.094,.013-.117*t),(k*(.124-.063*t),.852-.077*t,.063-.189*t),(k*.099,.766-.096*t,.1-.135*t),(k*.023,.757-.003*t,.119)],lambda v:.002+.012*sin(pi*(v*.87+.02)),[HAIR,'1e1b26','11121b'][j%3],h,4,6,.74)
        for j in range(6):
            curve([(-.019+k*.002,.798-.003*j,-.076),(k*.031,.796-.002*j,-.135),(k*(.083+j*.004),.739,-.079),(k*(.065+j*.003),.603-j*.014,-.071)],lambda v:(.012-.0015*j)*sin(pi*v)**.65+.00026,HAIR,h,4,6,.59,18)
        for j in range(4):
            curve([(k*.082,.764,.016),(k*.084,.734,-.067),(k*.078,.677,-.051),(k*.07,.61+.016*j,-.054+.008*j)],lambda v:.004+.008*(1.-v),HAIR,h,4,5,.69)
    for j in range(3):
        curve([(-.021,.786,-.096),(.0,.751,-.119),(.047+j*.004,.737,-.105),(.052+j*.004,.667+j*.009,-.09)],lambda v:(.003-j*.0007)*sin(pi*v)+.00019,HAIR,h,4,5,.57,17)
    oval((0,.775,.109),(.052,.041,.044),HAIR,h,4)
    sweep([(-.16,.765,.133),(-.13,.766,.133),(.12,.77,.133),(.162,.771,.133)],.0042,LITE,h,2,9)
    for k in [-1,1]:
        oval((.143*k,.768+.002*k,.133),(.012,.005,.005),GOLD,h,2,9,5)
        for j in range(3):
            curve([(0,.769,.165),(k*.016,.774+j*.008,.17),(k*.044,.77+j*.012,.156),(k*(.055-.006*j),.786+j*.009,.139)],lambda u:.001+.005*sin(u*pi),LITE,h,2)
    for r,z,c in [(.021,.153,GOLD),(.016,.164,EMERALD),(.01,.176,RED)]:
        oval((0,.771,z),(r,r,.009),c,h,2)
    for k,s in [(1,'R'),(-1,'L')]:
        def cord(p):return chain(['Cord'+str(j)+s for j in range(4)],p[1])
        def locks(p):return chain(['Lock'+str(j)+s for j in range(4)],p[1])
        def ribbon(u,v):
            return (k*(.004+.012*v+u*.020+.008*sin(6*v)),.758-v*(.424+.018*k+.023*u),.164+.139*v**.56+.009*sin(v*7)+u*.009)
        grid(ribbon,4,24,'275676',cord,10)
        for u in [0,1]:sweep([ribbon(u,v) for v in np.linspace(0,1,23)],.00105,'8fbdaa',cord,1,4)
        for i in range(6):
            curve([(k*.078,.738,.042),(k*(.084+i*.011),.573,.115),(k*.115,.486,.154),(k*(.116+.016*sin(i*6)),.25+.032*i,.239)],lambda u:.001+.011*(1-u),[HAIR,DARK,HAIR][i%3],locks,4,6,.54,16)
    # A broad volume, overlapping blade-shaped locks, irregular ends and
    # shorter flyaways. UV2.x runs across the scalp, UV2.y along growth.
    def curtain(u,v,d=0):
        x=u*2-1
        fullness=.059+.083*sin(min(1,v)*pi*.868)**.74
        return (x*fullness+.055*v*v+.008*sin(6*v)+.006*v*sin(6*x+7*v),
                .761-v*(.82+.055*cos(x*4)+.021*sin(8*x)),
                .118+.124*(1-exp(-v*7))+.112*v**3-.067*x*x+.005*sin(14*x+3*v)+d)
    for d in [.012,-.020]:
        grid(lambda u,v:curtain(u,v*(.866+.072*(1.-abs(2*u-1.))),d),60,30,'17161d',hair,6,False,lambda u,v:.72+.14*cos(22*u+2*v))
    for i in range(19):
        mid=(i+.5)/19
        sign=1 if i%2 else -1
        def lock(u,v):
            q=2*u-1
            bias=.026*sin(i*12.4+v*8.)*v+sign*.045*v**4
            u0=mid+q*(.062-.053*v**5)+bias
            v0=v*(.948+.068*sin(37*i)-.074*q*q+.021*sign*q)
            x,y,z=curtain(u0,v0)
            return x,y,z+.013+(.004+.0035*sin(16*i))*(1.-q*q)+.004*sin(i+7*v)
        grid(lock,8,36,['15151c','171620','1c1b22','141218'][i%4],hair,7,False,lambda u,v:.85+.15*sin(pi*u))
    for j in range(51):
        bias=sin(7.2*j)
        def wisps(u,v):
            f=(j+.5)/51
            if j%4==0: f=.01 if j%8==0 else .99
            mid=f+.036*sin(v*7+j)*v+.13*v**3*bias
            x,y,z=curtain(mid,v*(.86+.207*(.5+.5*sin(j*14.3))),.021+.016*sin(pi*v*1.2+j))
            return x+(u-.5)*(.0034 if j%3 else .0058)*(1.-v**2),y,z+.016*sin(7*v+j)*v*v
        grid(wisps,1,23,['13141b','2b2429','191923','111217'][j%4],hair,4)
    # Gathered locks sweep from the temples to the central clasp.
    for k in [-1,1]:
        for j in range(3):
            def bundle(u,v):
                a=v*pi*.5
                return (k*(.099+.005*sin(pi*u))*cos(a)*(.983-.026*j),
                         .769+.024*cos(a*2.3)+.044*sin(2*a)-.015*j+.02*(u-.5),
                         -.021+.145*sin(a)+.008*cos(pi*(u-.5)))
            grid(bundle,9,24,'15151d',h,7)

# Keys describe the action's line through the hips, spine, collarbone and hand.
# Arm tuples = shoulder pitch, abduction, elbow flex, forearm twist, wrist flex,
#                hand gesture (0 relaxed, 1 seal, 2 fist, 3 open palm)
stand=(1,9,18,-9,-6,0)
trail=(-23,22,9,-17,-8,3)
seal=(50,23,96,23,18,1)
high=(99,19,54,9,6,1)
draw=(19,68,82,32,16,2)
aim=(77,19,14,14,-3,1)
push=(78,27,19,-24,39,3)
wide=(8,83,19,-36,-12,3)
cross=(48,3,95,61,24,1)
def pose(yaw=-12,pitch=2,roll=0,r=stand,l=stand,wind=0,leg=0):
    q={'Hip':(pitch*.19,yaw*.27,roll*.29),'Waist':(pitch*.36,yaw*.39,roll*.29),
       'Chest':(pitch*.45,yaw*.34,roll*.42),'Neck':(-pitch*.35,-yaw*.38,-roll*.44),'Head':(-pitch*.45,-yaw*.5,-roll*.46)}
    for s,k,H in [('R',1,r),('L',-1,l)]:
        x,z,flex,twist,bend,f=H
        q['Collar'+s]=(0,k*(x*.13-3),k*z*.135)
        q['Arm'+s]=(x, -k*(z*.16+max(0,x-40)*.04), k*z*.78)
        q['Elbow'+s]=(flex,k*twist,k*(4 if f==1 else 0))
        q['Wrist'+s]=(bend,k*(-14 if f==1 else 5),k*(9 if f==1 else -5))
        q['Silk'+s]=(-x*.44-flex*.38-wind*13,0,-k*z*.32)
        q['Thigh'+s]=(10+leg*k*21-wind*16,0,k*(5+4*wind))
        q['Knee'+s]=(-15-leg*k*9-wind*20,0,0)
        q['Foot'+s]=(-13-22*wind,0,0)
        for j in range(4):
            q['Hem'+str(j)+s]=(-wind*(21 if not j else 7)-leg*k*3,0,k*(1+wind*2))
            q['Lock'+str(j)+s]=(-wind*10,-yaw*.16,k*2)
            q['Cord'+str(j)+s]=(-wind*10,-yaw*.165,k*.7)
        for i in range(5):
            curl=([17,18,19,24,31],[22,2,2,56,62],[32,63,66,72,74],[19,5,6,8,10])[f][i]
            for j in range(3):
                spread=([0,9,2,-5,-13][i] if f==3 else [0,2,0,-1,-3][i]) if j==0 else 0
                q['D%d%d%s'%(i,j,s)]=(spread+((17 if f==3 else -42) if i==0 and not j else 0),0,-k*curl*[.92,1.24,.69][j])
    for i in range(6):q['Hair'+str(i)]=(-wind*(17 if not i else 5),-yaw*.105,1+roll*.12)
    return q
idle=pose(-19,1,0,stand,(-6,12,24,4,0,0),.09,.47)
ready=pose(-34,-5,4,seal,cross,.28,.79)
flare=pose(19,12,-7,aim,trail,.82,.95)
sweep_r=pose(-53,-4,8,draw,aim,.48,-.56)
sweep_l=pose(38,8,-9,aim,wide,.7,.56)
above=pose(-23,-12,2,high,(69,46,76,-27,17,1),.54,.72)
hover=pose(-12,4,2,(8,12,21,-6,0,0),stand,.16,.33)
clips={
'Idle':[(0,idle),(1.85,hover),(3.7,idle)],
'Fly':[(0,pose(-14,32,3,trail,trail,.92,.96)),(.65,pose(-9,37,-2,trail,trail,1.,.72)),(1.3,pose(-14,32,3,trail,trail,.92,.96))],
'Frost':[(0,pose(6,-6,0,cross,cross,.16,.6)),(.137,pose(-28,-8,7,high,seal,.35,.93)),(.32,pose(-51,2,8,wide,push,.57,-.44)),(.48,pose(-36,6,4,trail,push,.41,-.39)),(.78,idle)],
'Dash':[(0,pose(9,23,-6,draw,trail,.5,.8)),(.103,pose(-9,58,4,trail,trail,1.26,1)),(.264,pose(-20,41,7,trail,wide,1.,.8)),(.54,hover)],
'Hit':[(0,pose(-18,-23,-9,wide,draw,.46,.66)),(.129,pose(-22,-17,-3,draw,draw,.4,.73)),(.39,idle)],
'Sight':[(0,pose(-32,4,-2,seal,stand,.33,.6)),(1.,pose(-27,2,1,cross,stand,.24,.75)),(2.,pose(-32,4,-2,seal,stand,.33,.6))],
'Death':[(0,hover),(.38,pose(-21,-13,-5,wide,stand,.41,.86)),(1.14,pose(5,68,22,stand,stand,.28,.1))]}
# The pelvis drives the strike. The hand and cloth trail the torso by
# progressively larger intervals. The last key has enough room for recovery.
coil=pose(-53,-12,8,(46,37,97,29,21,1),cross,.42,.95)
brace=pose(-45,-9,8,(49,34,92,33,20,1),cross,.4,.92)
thrust=pose(23,14,-9,(76,17,8,15,-5,1),(-32,36,11,-14,-3,3),.79,1)
follow=pose(29,19,-11,(69,16,8,16,-8,1),(-46,34,11,-13,-11,3),.91,1)
clips.update({
'Gather':[(0,idle),(.165,pose(-17,3,-3,(8,62,38,-18,9,3),wide,.13,.54)),
          (.344,pose(-31,-5,3,draw,(33,38,62,-5,26,3),.22,.69)),
          (.549,ready),(.692,brace),(.772,brace),(.83,coil)],
'Release':[(0,coil),(.039,pose(-36,-5,6,(43,39,97,29,20,1),cross,.36,.95)),
           (.089,pose(5,9,-4,(69,29,46,18,0,1),(-2,47,32,0,2,3),.47,.97)),
           (.133,thrust),(.191,follow),(.259,pose(25,10,-7,aim,trail,.89,1)),
           (.362,pose(25,11,-7,aim,trail,.79,.86)),(.529,pose(4,4,-1,(54,23,24,-5,-5,1),trail,.34,.7)),(.76,idle)],
'CutRight':[(0,pose(-33,1,7,draw,cross,.24,.56)),(.069,pose(-41,-6,8,(36,65,76,28,21,1),cross,.24,.57)),
            (.119,pose(-5,4,2,(62,54,42,23,5,1),cross,.35,.71)),(.176,flare),
            (.231,pose(33,10,-8,(67,6,12,38,-10,1),trail,.63,.93)),(.317,pose(25,6,-6,(63,10,18,21,-7,1),trail,.54,.74)),(.51,idle)],
'CutLeft':[(0,sweep_l),(.072,pose(41,-3,-9,cross,(23,66,78,24,16,1),.4,.34)),
           (.132,pose(-5,8,6,wide,(69,35,34,21,3,1),.43,-.38)),
           (.19,pose(-44,12,8,wide,(68,12,12,27,-8,1),.67,-.73)),
           (.256,pose(-48,9,8,trail,aim,.69,-.69)),(.382,pose(-32,1,5,draw,(53,27,24,12,1,1),.46,-.31)),(.59,idle)],
'Cleave':[(0,ready),(.095,above),(.137,pose(-31,-16,1,(129,17,42,9,1,1),cross,.46,.8)),
          (.201,pose(11,16,-3,(94,22,9,4,4,1),wide,.58,1)),
          (.256,pose(34,27,-14,(32,7,11,16,-14,1),trail,.87,1)),(.33,pose(35,20,-13,(34,13,12,23,-11,1),trail,.93,.89)),
          (.475,pose(14,8,-7,(46,21,18,20,-8,1),trail,.45,.82)),(.69,idle)],
'Rain':[(0,ready),(.143,pose(-42,7,8,seal,cross,.29,.73)),(.241,above),
        (.312,pose(-23,-13,5,(146,23,14,6,3,1),cross,.76,1)),
        (.399,pose(-19,-11,4,(146,23,11,8,6,1),wide,.75,.94)),
        (.489,pose(11,11,-8,(84,57,11,-6,-8,1),trail,.77,.77)),
        (.594,pose(21,19,-7,(34,24,18,1,-8,1),trail,.91,.65)),(.92,idle)],
'Thunder':[(0,pose(-28,-7,6,draw,seal,.32,.6)),(.041,pose(-31,-10,6,(46,41,78,18,13,2),cross,.38,.9)),
           (.101,pose(14,12,-7,push,trail,.78,1)),(.159,pose(25,16,-8,(79,21,7,-26,48,3),trail,.97,1.)),
           (.234,pose(17,6,-3,(85,22,18,-26,51,3),trail,.75,.8)),(.35,pose(16,7,-4,(82,24,12,-28,46,3),trail,.65,.86)),
           (.469,pose(2,4,-3,(57,38,44,-19,21,2),trail,.3,.79)),(.689,idle)]})
def polish(keys):
    # Shape-preserving cubic interpolation avoids corner snaps and overshoot.
    times=np.array([s for s,q in keys])
    names=list(keys[0][1])
    poses=np.array([[q[n] for n in names] for s,q in keys],float)
    delta=np.diff(poses,axis=0)/np.diff(times)[:,None,None]
    slope=np.zeros_like(poses)
    a,b=delta[:-1],delta[1:]
    slope[1:-1]=np.where(a*b>0,2*a*b/np.where(abs(a+b)>.0001,a+b,1),0.)
    def lag(n):
        if n.startswith('Silk'):return .052
        if n.startswith(('Lock','Cord','Hair','Hem')):return .023+.017*int(n.rstrip('RL')[-1])
        if n.startswith(('D','Wrist')):return .013
        if n.startswith('Elbow'):return .007
        return 0.
    delays=np.array([lag(n) for n in names])
    ids=np.arange(len(names))
    frames=[]
    for t in np.linspace(0,times[-1],round(times[-1]*60)+1):
        ts=np.clip(t-delays,0,times[-1])
        j=np.clip(np.searchsorted(times,ts)-1,0,len(times)-2)
        h=times[j+1]-times[j]
        u=((ts-times[j])/h)[:,None]
        p0,p1=poses[j,ids],poses[j+1,ids]
        val=p0+(p1-p0)*(3-2*u)*u*u+(slope[j,ids]*(1-u)-slope[j+1,ids]*u)*(h[:,None]*u*(1-u))
        frames.append((t,dict(zip(names,val))))
    return frames
for name in ['CutRight','CutLeft','Cleave','Thunder','Frost','Rain','Gather','Release','Hit','Dash']:
    clips[name]=polish(clips[name])
def quat(p):
    x,y,z=map(lambda v:radians(v*.5),p)
    a,b,c=cos(x),cos(y),cos(z)
    i,j,k=sin(x),sin(y),sin(z)
    return [b*i*c+j*a*k,j*a*c-b*i*k,b*a*k-j*i*c,b*a*c+j*i*k]
def export(name):
    blob=bytearray()
    doc=dict(asset=dict(version='2.0',generator='Cloud Duel / Loom 6'),bufferViews=[],accessors=[],nodes=[],animations=[])
    def add(arr,kind,dtype=5126):
        a=np.asarray(arr,dtype={5126:'<f4',5123:'<u2',5125:'<u4'}[dtype])
        assert np.isfinite(a).all()
        vi=len(doc['bufferViews'])
        buf=a.tobytes()
        doc['bufferViews'].append(dict(buffer=0,byteOffset=len(blob),byteLength=len(buf)))
        blob.extend(buf);blob.extend(bytes((-len(blob))%4))
        ac=dict(bufferView=vi,componentType=dtype,count=len(a),type=kind)
        if kind in ['VEC3','SCALAR']:
            ac.update(min=np.atleast_1d(a.min(axis=0)).tolist(),max=np.atleast_1d(a.max(axis=0)).tolist())
        doc['accessors'].append(ac)
        return vi
    mat=[]
    for n,p in bones.items():
        m=np.eye(4);m[3,:3]=-p;mat.append(m)
        node=dict(name=n,translation=(p-bones.get(parents[n],0)).tolist())
        children=[index[k] for k in bones if parents[k]==n]
        if children:node['children']=children
        doc['nodes'].append(node)
    doc['skins']=[dict(name=name,joints=list(index.values()),skeleton=0,inverseBindMatrices=add(mat,'MAT4'))]
    doc['nodes'].append(dict(name='Silhouette',mesh=0,skin=0))
    doc.update(scene=0,scenes=[dict(nodes=[0,len(bones)],name=name)])
    a=np.array(vtx);p=a[:,:3];tri=np.array(tris)
    # Standard CCW front face: clockwise rings go down the model.
    tri=tri[:,[0,2,1]]
    u,v,w=p[tri].transpose(1,0,2)
    f=np.cross(v-u,w-u)
    good=np.linalg.norm(f,axis=1)>1e-12
    tri=tri[good];f=f[good]
    norm=np.zeros_like(p)
    for z in range(3):np.add.at(norm,tri[:,z],f)
    norm[np.linalg.norm(norm,axis=1)<1e-13]=[0,1,0]
    norm/=np.linalg.norm(norm,axis=1,keepdims=True)
    # Use the longitudinal tangent rather than a face derivative. It travels
    # down each strand with the rig, avoiding abrupt changes at triangle edges.
    tan=np.zeros_like(p)
    for base,rows,cols in patches:
        sl=slice(base,base+rows*cols)
        tan[sl]=np.gradient(p[sl].reshape(rows,cols,3),axis=0).reshape(-1,3)
    tan-=norm*(tan*norm).sum(axis=1,keepdims=True)
    bad=np.linalg.norm(tan,axis=1)<1.e-8
    tan[bad]=np.cross(norm[bad],np.eye(3)[np.argmin(abs(norm[bad]),axis=1)])
    tan/=np.linalg.norm(tan,axis=1,keepdims=True)
    attributes=dict(TANGENT=add(np.column_stack((tan,np.ones(len(p)))),'VEC4'),POSITION=add(p,'VEC3'),NORMAL=add(norm,'VEC3'),COLOR_0=add(a[:,3:6],'VEC3'),TEXCOORD_0=add(a[:,6:8],'VEC2'),TEXCOORD_1=add(a[:,16:18],'VEC2'),JOINTS_0=add(a[:,8:12],'VEC4',5123),WEIGHTS_0=add(a[:,12:16],'VEC4'))
    doc['meshes']=[dict(name=name,primitives=[dict(attributes=attributes,indices=add(tri.flatten(),'SCALAR',5125),material=0)])]
    doc['materials']=[dict(name='Damask',doubleSided=True,pbrMetallicRoughness=dict(metallicFactor=.18,roughnessFactor=.53))]
    for label,keys in clips.items():
        anim=dict(name=label,samplers=[],channels=[])
        times=add([k for k,p in keys],'SCALAR')
        for n in bones:
            if n=='Root':continue
            values=[p[n] if len(p[n])==4 else quat(p[n]) for k,p in keys]
            anim['channels'].append(dict(sampler=len(anim['samplers']),target=dict(node=index[n],path='rotation')))
            anim['samplers'].append(dict(input=times,output=add(values,'VEC4')))
        doc['animations'].append(anim)
    doc['buffers']=[dict(byteLength=len(blob))]
    data=json.dumps(doc,separators=(',',':')).encode()
    data+=b' '*((-len(data))%4)
    out=struct.pack('<4sIII4s',b'glTF',2,len(data)+len(blob)+28,len(data),b'JSON')
    dest=Path(__file__).resolve().parents[1]/'art'/(name+'.glb')
    dest.write_bytes(out+data+struct.pack('<I4s',len(blob),b'BIN\0')+blob)
    print(name,'bones',len(bones),'clips',len(clips),'vertices',len(p),'tris',len(tri),'bytes',dest.stat().st_size)
if __name__=='__main__':
    for armor in [False,True]:
        vtx.clear();tris.clear();patches.clear()
        body(armor);train(armor)
        arms(1,'R',armor);arms(-1,'L',armor);head()
        export('HanLiArmor' if armor else 'HanLi')
