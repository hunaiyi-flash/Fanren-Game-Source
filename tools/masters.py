"""Clothing, face, beard and combat choreography for the two elders."""
import tailor as rig
from tailor import *
import visage, elder, choreography, brocade, fencing

def collar(k,s,plate,bind):
    if not cloud:return elder.robe(k,plate,bind)
    # Cloth epaulettes, sleeve flares and raised piping.
    def panel(u,v,d=0):
        q=2*u-1
        return (k*(.084+.235*v+.018*abs(q)),.577-.041*v+(.015 if cloud else -.041)*v**3-.122*q*q+d,.154*q*(.94+.14*v))
    grid(panel,22,12,accent,plate,8)
    for u in [0,1]:
        sweep([panel(u,v,.004) for v in np.linspace(0,1,14)],.004,edge,plate,2)
    for v in [.88,.94,1]:
        sweep([panel(u,v,.005) for u in np.linspace(0,1,27)],.0026 if v!=1 else .005,edge,plate)
    lat([(.426,.086,.104,k*.215,0),(.374,.105,.109,k*.229,0),(.308,.099,.11,k*.241,0),(.197,.1,.113,k*.25,0)],outer,bind,8,32,.023)
    for j in range(4):
        a=j*pi*.5
        def bamboo(u,v):
            phi=a+.49*v+u*.08
            return k*(.221+v*.031+.109*sin(phi)),.425-.218*v,.119*cos(phi)
        grid(bamboo,2,9,accent,bind,1)
        for i in range(5):
            phi=a+i*.092
            def leaf(u,v):
                aa=phi+v*(.76 if i%2 else -.62)
                y=.388-.032*i+.041*v+.014*(2*u-1)*sin(v*pi)
                return k*(.219+(.43-y)*.16+.108*sin(aa)),y,.118*cos(aa)
            grid(leaf,3,7,accent,bind,1)
    # Woven dark border on each bell sleeve.
    for j in range(2):
        y=.228-j*.014
        lat([(y,.106,.115,k*.252,0),(y-.008,.106,.115,k*.252,0)],edge,bind,2)

def garment():
    # Overcoat with a separate pleated back, ground-length skirt and fabric stole.
    for side in [-1,1]:
        def shawl(u,v,d=0):
            x=.071+.113*u+.018*sin(v*7)+.043*v
            return side*x,.563-v*(1.362-.16*u),-.043-.131*(1-exp(-v*22))-.063*v+.053*u**2-d+.009*sin(17*u+5*v)
        def bind(p):return torso(p) if p[1]>.014 else skirt(p)
        if cloud:grid(shawl,12,32,shawlcol,bind,10)
        for u in ([.01,.052,.929,.986] if cloud else []):
            sweep([shawl(u,v,.004) for v in np.linspace(0,1,35)],.0029,edge if u>.5 else accent,bind,2 if u>.5 else 1)
        def cape(u,v,d=0):
            a=side*u*2.06
            f=.011*sin(26*u+v*2)+.005*cos(13*u-v*3)
            return ((.223+.142*v*v+f+d)*sin(a),.505-1.374*v+.035*v*sin(u*8),(.145+.172*v*v+f+d)*cos(a)+.183*v*v)
        grid(cape,32,34,outer,bind,11,False,lambda u,v:.87+.14*sin(26*u+v*2))
        for u in [.012,.073,.864,.954,.996]:
            sweep([cape(u,v,.006) for v in np.linspace(0,1,31)],.004 if u<.09 else .007,edge if u<.95 else accent,bind,1)
        for v in [.063,.078,.91,.948,.985]:
            sweep([cape(u,v,.005) for u in np.linspace(0,1,48)],.0028,edge,bind,2,4)
        # Embroidered stems curve diagonally down the coat.
        for stem in range(3):
            def motif(v):return .045+.195*stem+.208*v+.063*sin(6*v),.095+.819*v
            sweep([cape(*motif(v),.009) for v in np.linspace(0,1,34)],.0026,accent,bind,1,4)
            for j in range(11):
                u,v=motif(.034+j*.082)
                grid(lambda a,b:cape(u+(.12 if j%2 else -.102)*b,v+.046*b+.012*sin(pi*b)*(a-.5)*2,.009),2,8,accent if j%4 else edge,bind,1)
        for u in [.98,.94]:
            curve([cape(u,.236,.013),cape(u,.42,.067),cape(u,.62,.041),cape(u,.72,.018)],.003,edge,bind,2)
    if cloud:
        lat([(.595,.062,.065,0,0),(.58,.079,.082,0,0),(.509,.099,.106,0,0)],'3b2130','Neck',8)
        for j in range(3):
            lat([(.589-j*.018-d,.074+j*.009,.076+j*.01,0,0) for d in (0,.003)],edge,'Neck',2)
    else:
        elder.scarf()
    # Woven sash, clasp and hanging jade beads.
    for j in range(3):
        y=.082-.024*j
        lat([(y-d,.177,.134,0,-.011) for d in [0,.023]],'5c4331' if j!=1 else accent,belt,1)
    for j in range(8):
        oval((.159+.014*sin(j),-.01-.03*j,-.18),(.011,.017,.011),edge if j%2 else '497e6c',skirt,3,8,5)

def features():
    h='Head'
    start=len(vtx)
    def strands(path,*args):
        if not cloud and path[0][1]>.755:return
        curve(path,*args)
    visage.create(grid,vtx,oval,strands)
    for row in vtx[start:]:
        if row[7]==13:
            y=row[1]
            if not cloud:
                row[0]*=1.109+.135*exp(-((y-.616)/.047)**2)
                row[2]-=.005*exp(-((y-.653)/.022)**2)*exp(-(row[0]/.021)**2)
            else:
                row[0]*=.968-.063*exp(-((y-.619)/.038)**2)
                row[2]-=.004*exp(-((y-.665)/.022)**2)*exp(-(row[0]/.017)**2)
    if not cloud:return elder.groom()
    lat([(.861,.004,.004,0,.019),(.843,.063,.075,0,.017),(.8,.094,.108,0,.006),(.756,.103,.113,0,.012),(.724,.097,.089,0,.029),(.66,.086,.061,0,.054),(.582,.059,.055,0,.077)],'191719',h,4,48,.016)
    for k in [-1,1]:
        for j in range(17):
            v=j/16
            curve([(k*.007,.761+.045*v,-.102+.033*v),(k*(.082+.044*v),.762+.11*v,-.114+.024*v),(k*.121,.75+.092*v,.08),(0,.812,.113)],lambda t:.001+.012*sin(pi*t),['141322','282633','18151a','201d24'][j%4],h,4,6,.72)
        for j in range(4):
            curve([(k*.068,.744,-.06),(k*.102,.738,-.02),(k*.081,.625,-.015),(k*.064,.605,-.016)],.006,'19151b',h,4)
    if cloud:
        for k in [-1,1]:
            lock_start=len(vtx)
            for j in range(5):
                curve([(k*(.062+j*.004),.765,-.081),(k*(.103+j*.004),.554,-.151),(k*.132,.448,-.228),(k*(.102+.006*j),.044-.027*j,-.247)],lambda t:.009*(1-.84*t**6),'201828',lambda p:blend('Chest','Head',(p[1]-.49)*5.2),4,6,.55,28)
            for row in vtx[lock_start:]:row[7]+=.34375*k
        oval((0,.829,.072),(.054,.047,.063),'151324',h,4)
        for j in range(38):
            u=j/37-.5
            curve([(u*.15,.817,.073),(u*.235,.617,.14),(u*.30,.14,.24),(u*.272+.061,-.301+.066*cos(j*.5),.474+.049*sin(13*u))],lambda t:(.015+.005*cos(6*u))*(1-.94*t**9),['171522','1e1825','241c25'][j%3],hair,6,7,.56,27)
        for j in range(4):
            curve([(-.055,.791+j*.004,.093),(0,.83,.153),(.04,.841,.121),(.062,.809,.082)],.003,edge,h)
        return

for cloud in [False,True]:
    outer,accent,edge,shawlcol=('d8d6c9','86786d','d7bf89','f6eddb') if cloud else ('756d48','2b2c1e','a78e56','bfb9a5')
    rig.CLOTH='ddd6c7' if cloud else '403935'
    rig.NAVY=accent
    rig.GOLD=edge
    rig.JADE=accent
    vtx.clear();tris.clear();patches.clear()
    collar.elder=not cloud
    body(False)
    train(False)
    for k,s in [(1,'R'),(-1,'L')]:arms(k,s,False,collar)
    for p in vtx:
        if round(p[7]) in [1,8,10,11,12,3] and p[5]>p[3]*1.16:
            p[3:6]=color(outer if round(p[7]) in [11,12,1] else accent)
    # Warm, muted brown undergarment. The pale stole is a separate surface.
    if not cloud:
        for p in vtx:
            if p[7]==1 and -.17<p[1]<.571 and abs(p[0])<.165 and p[2]<-.064:
                p[3:6]=color('463736' if p[0]*p[1]<0 else '2b3128')
    if not cloud:
        for row in vtx:
            if round(row[7])==12:
                v=row[17]
                row[3:6]=color('514c36' if v<.51 else '352f25')
            if row[7]==1 and row[1]>.13 and abs(row[0])<.155 and row[2]<-.06:
                row[3:6]=color('474250' if row[0]*row[1]>.0 else '3b4532')
    garment()
    features()
    if not cloud:
        for r in vtx:
            # Keep the hair cap, the beard and facial features on the same scale.
            if r[7] in [4,13] or r[1]>.629:
                r[0]*=1.063
                r[2]*=1.036
                r[1]=.596+(r[1]-.596)*1.034
    if cloud:brocade.ornaments()
    for n in ['SweepLeft','Lunge','Backcut','Sunder','Ascend','Reprise','BladeCatch','SlipLeft','SlipRight','AdvancingPalm','CrushPalm','Thrown','BindYield','SideSlip','DrivenBack']:clips.pop(n,None)
    clips.update(choreography.strokes(cloud))
    clips.update(fencing.choreograph(cloud))
    export('YunLu' if cloud else 'LiHuayuan')
