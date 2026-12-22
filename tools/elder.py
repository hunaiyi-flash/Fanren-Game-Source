"""Curved cloth panels and groom for Li Huayuan."""
from tailor import *
from math import sqrt

def groom():
    h="Head"
    rng=np.random.default_rng(5713)
    black=['14141c','16161d','1b1920','1e1c25','16171c','22202a']
    # Continuous widow's peak to crown, with an independent direction for each lock.
    def comb(u,v,d=0):
        a=u*TAU
        fore=max(0,cos(a))
        line=.682+.086*fore**.5-.012*exp(-((sin(a)*6)**2))*fore-.061*max(0,-cos(a))
        r=cos(v*pi*.48)*(1.+.08*sin(v*pi))
        f=.0017*cos(a*53+sin(v*5.8)*2)+.001*cos(a*74+sin(v*9))
        return (sin(a)*r*(.097+d+f),line+(.857-line)*sin(v*pi*.5),.013+.043*v-cos(a)*r*(.112+f+d))
    grid(comb,130,29,'15151b',h,4,True)
    for j in range(83):
        u=j/83.
        path=[comb(u+.008*sin(t*4+j*.3),t,.001) for t in np.linspace(0,.924,17)]
        sweep(path,lambda t:.00033+.0022*sin(t*pi)**.65,black[j%6],h,4,4,.54)
    for k in [-1,1]:
        # Feather the step from the temporal hairline into the sideburns.
        for j in range(28):
            a=j/27.
            curve([(k*(.081+.004*a),.678+.058*a,-.017-.046*a),
                   (k*.099,.711+.049*a,-.021-.026*a),
                   (k*.108,.754+.021*a,.04),(k*.064,.829,.087)],
                   lambda t:.001+.0048*sin(t*pi)**.4,black[j%6],h,4,5,.71)
        for i in range(12):
            x=k*(.085+.00067*i)
            curve([(k*.078,.742,-.063),(x,.711,-.04),(x,.674,-.025-i*.0019),(k*.07,.637-.012*rng.random(),-.033)],lambda t:.0038*(1.-t**3),black[i%6],h,4,5)
        # A small number of fine ash-grey hairs at the temples.
        for i in range(6):
            curve([(k*.091,.726,-.051+i*.003),(k*.099,.751,-.021),(k*.098,.805,.057),(k*.052,.826,.083)],.00062,'54515a',h,4,4)
    oval((0,.864,.055),(.058,.052,.062),'17161f',h,4,32,16)
    for j in range(38):
        a=TAU*j/38
        curve([(.033*sin(a),.817,.061+.034*cos(a)),(.079*sin(a),.873,.06+.086*cos(a)),(.047*sin(a+.5),.928,.06+.05*cos(a+.5)),(.004,.912,.05)],lambda t:.004+.003*sin(t*pi),black[j%6],h,4,5)
    for j in range(4):
        y=.826+.005*j
        lat([(y-d,.05,.059,0,.062) for d in (0,.0055)],'523a2a' if j!=2 else 'b69960',h,2)
    sweep([(-.091,.834,.054),(-.063,.836,.052),(.104,.849,.057)],.0033,'9c7853',h)
    oval((.095,.849,.057),(.012,.007,.008),'598274',h,3)
    # Curved ribbons fall at different depths and part over the collar.
    for j in range(56):
        u=(j/55.-.5)*2
        y0=.026+.072*u*u+rng.uniform(-.04,.055)
        z=.328+.035*sin(j*.86)
        curve([(u*.064,.806,.089),(u*.102,.614,.149),(.022+u*.113,.317,.242),(-.034+u*.136,.186,z),(-.021+u*.124,y0,z+.044)],lambda t:(.007+.004*sin(t*pi))*(1.-.99*t**7),black[j%6],hair,6,6,.52,23)
    # Cheek and jaw scruff is grown over a tapered core, then broken into locks.
    def beard(p):return blend("Chest",h,.79+(p[1]-.513)*2.29)
    lat([(.611,.048,.029,0,-.074),(.596,.067,.042,0,-.070),(.557,.064,.042,0,-.087),(.534,.044,.027,0,-.105),(.52,.016,.009,0,-.119)],'18161a',beard,4,52,.034)
    for k in [-1,1]:
        for j in range(64):
            u=j/63.
            x=k*u
            drop=.504+.049*u**1.6+rng.uniform(-.009,.013)
            root=.608+.049*u**1.7+rng.uniform(-.003,.004)
            curve([(.076*x,root,-.097+.05*u**2),(.087*x,.6,-.111+.033*u**2),(.073*x,.554,-.142+.04*u**2),(.05*x+.002*sin(j*2),drop,-.133+.026*u+.006*sin(j*.86))],lambda t:(.0026+.0013*sin(t*pi))*(1-.98*t**3),black[j%6] if j%17 else '454049',beard,4,5,.79,14)
        for j in range(18):
            u=j/17.
            curve([(k*.078,.692-u*.028,-.027-u*.017),(k*.091,.638,-.049),(k*.081,.597,-.049-u*.034),(k*.041,.547+.014*u,-.079-u*.041)],lambda t:.0039*(1.-.97*t**5),black[j%6],beard,4,5)
        for j in range(14):
            u=j/13.
            curve([(k*.0002,.642-u*.011,-.103),(k*.019,.641-.012*u,-.111),(k*.035,.629-.022*u,-.105),(k*(.055-.007*u),.615-u*.036,-.093)],lambda t:.001+.0022*sin(t*pi),black[j%6],h,4,5)
        # Heavy, subtly peaked brows.
        for j in range(6):
            curve([(k*.012,.702+j*.001,-.094),(k*.027,.707+j*.001,-.096),(k*.049,.716+j*.0004,-.083),(k*.062,.71,-.069)],lambda t:.00025+.0013*sin(t*pi)**.51,black[j%6],h,4,4)

def robe(k,plate,bind):
    # Layered shoulder cut from the same fabric as the outer sleeve.
    def folds(u,v,d=0):
        a=TAU*u
        r=.091+.015*v+.006*sin(a*6+v*3.)
        return (k*(.205+.05*v+(r+d)*sin(a)),.507-.261*v-.044*sin(a)+.019*sin(v*6+a*3),(.105+.017*v+d)*cos(a))
    grid(folds,43,21,"a59b70",bind,8,True,lambda u,v:.79+.22*cos(TAU*u*6+v*3.))
    for j in range(4):
        v=.855+j*.035
        sweep([folds(u,v,.004) for u in np.linspace(0,1,45)],.0028 if j!=1 else .006,'6e613d' if j!=3 else '392f25',bind,1)
    for j in range(5):
        u0=.102+j*.194
        def leaf(u,v):
            return folds(u0+v*.053+.023*sin(v*5.),.05+.815*v,.008)
        sweep([leaf(.5,v) for v in np.linspace(0,1,25)],lambda t:.001+.0028*(1.-t),'393521',bind,1,4)
        for m in range(6):
            def bamboo(u,v):
                q=m*.108-.013+.23*v
                return folds(u0+.05*q+.023*sin(q*5.)+(-1)**m*.089*v+.014*(2*u-1)*sin(pi*v),.09+.812*q,.008)
            grid(bamboo,3,8,'393423',bind,1)
    def shoulder(u,v,d=0):
        a=(u-.5)*pi
        return (k*(.079+.207*v+.014*sin(v*pi)),.565-.102*v**2-.116*(1-cos(a))+d,.134*sin(a))
    grid(shoulder,25,19,'5a5239',plate,1)
    for j in range(5):
        sweep([shoulder(u,.58+.061*j,.002) for u in np.linspace(0,1,30)],.0033,'827453' if j%2 else '443d2e',plate,1,5)

def scarf():
    lat([(.568,.067,.079,0,.012),(.549,.089,.091,0,.011),(.496,.138,.117,0,.018),(.48,.149,.117,0,.018)],'838072','Chest',10,46,.034)
    lat([(.606,.057,.065,0,-.001),(.584,.064,.073,0,-.002),(.546,.111,.082,0,.0),(.489,.135,.106,0,.0)],'414647','Chest',8,36,.03)
    # Pale silk returns up the left shoulder rather than two straight lapels.
    for k in [-1,1]:
        def drape(u,v,d=0):
            z=-.041-.143*(1-exp(-v*13))+.034*u*u+.007*sin(u*17+v*6.)-d
            x=.064+.113*u+.027*sin(v*3.6)-(.062 if k<0 else .019)*v**2
            return k*x,.595-.053*u-v*(.451-.124*u),z-.016*sin(pi*v)
        grid(drape,25,30,'cabfa3',torso,10,False,lambda u,v:.78+.155*sin(17*u+6*v))
        for u in [.015,.06,.934,.986]:
            sweep([drape(u,v,.003) for v in np.linspace(0,1,25)],.0017,'7e735b',torso,1,4)
        def back(u,v,d=0):
            a=v*pi*.75
            return k*(.071+.115*u+.008*sin(v*5)),.554-.12*v+.021*sin(a*2)-.045*u,.0-.059+.224*sin(min(pi*.5,a))+.007*sin(18*u)+d
        grid(back,22,18,'bcb9a5',torso,10)
    def sling(u,v,d=0):
        a=u*pi
        return (-.154*cos(a),.327-.17*sin(a)-.099*v+.091*u,-.13-.092*sin(a)-.009*sin(v*16+u*3)-d)
    grid(sling,46,16,"b7b29d",torso,10,False,lambda u,v:.73+.16*cos(v*16+u*3))
    for v in [.03,.075,.92,.978]:
        sweep([sling(u,v,.006) for u in np.linspace(0,1,37)],.002,'86785c',torso,1,5)
    for j in range(2):
        def stole(u,v,d=0):
            x=.087+.089*u-.035*sin(v*5+j)+.019*v
            return x,.4-v*(1.273-.076*u-.084*j),-.204-.097*v-.042*sin(v*4)+.018*u+.006*cos(u*17-v*7)-.014*j-d
        def fall(p):return torso(p) if p[1]>.01 else skirt(p)
        grid(stole,17,38,"c6c1ab",fall,10,False,lambda u,v:.69+.19*cos(u*17-v*7))
        for u in [.014,.068,.965]:
            sweep([stole(u,v,.003) for v in np.linspace(0,1,33)],.002,'8b805d',fall,1,5)
        for i in range(9):
            u=.284+.034*i
            sweep([stole(u+.13*sin(v*6),(v*.24+.121),.005) for v in np.linspace(0,1,17)],.0011,'453f36',fall,1,4)
