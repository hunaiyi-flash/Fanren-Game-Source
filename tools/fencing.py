"""Bake a linked pair of sword and palm phrases, at 60 Hz, to both skeletons."""
import numpy as np
from tailor import pose,quat,idle,hover,seal,trail,draw,wide,push,stand,high
from choreography import shape

def linked(*keys):
    """Shortest-arc quaternion curves with tangent-plane cubic interpolation.
    Use the longer interval for tangent damping so a fast cut cannot produce
    a large overshoot in the preceding anticipation or following recovery.
    """
    names=list(keys[0][1])
    times=np.array([t for t,p in keys])
    q=np.array([[quat(p[k]) for k in names] for t,p in keys])
    dot=lambda a,b:np.sum(a*b,axis=-1,keepdims=True)
    for i in range(1,len(q)):
        q[i]*=np.where(dot(q[i],q[i-1])<0,-1.,1.)
    tangents=np.zeros_like(q)
    diff=np.diff(q,axis=0)/np.diff(times)[:,None,None]
    a,b=diff[:-1],diff[1:]
    # Damp opposing turns, keep momentum through a guard transition.
    tangents[1:-1]=(a+b)*np.minimum(.46,np.sqrt(np.minimum(dot(a,a),dot(b,b))/(dot(a+b,a+b)+1e-8))*.9)
    tangents-=dot(tangents,q)*q
    def lag(n):
        if n in ('Hip','ThighL','ThighR','KneeR','KneeL'):return -.029
        if n in ('Head','Neck','Waist'):return -.014
        if n.startswith('Elbow'):return .005
        if n.startswith(('Wrist','D')):return .009
        if n.startswith('Silk'):return .047
        if n.startswith(('Hair','Lock','Cord','Hem')):return .019+int(n.rstrip('RL')[-1])*.019
        return 0.
    offset=np.array([lag(n) for n in names])
    ids=np.arange(len(names))
    result=[]
    for t in np.linspace(0,times[-1],round(times[-1]*60)+1):
        f=np.clip(t-offset,0,times[-1])
        i=np.clip(np.searchsorted(times,f)-1,0,len(times)-2)
        h=times[i+1]-times[i]
        u=((f-times[i])/h)[:,None]
        v=(q[i+1,ids]-q[i,ids])*u*u*(3-2*u)+q[i,ids]
        v+=h[:,None]*u*(1-u)*(tangents[i,ids]*(1-u)-tangents[i+1,ids]*u)
        v/=np.linalg.norm(v,axis=-1,keepdims=True)
        result.append((t,dict(zip(names,v))))
    return result

def choreograph(yun):
    palm=(42,15,64,2,-5,3)
    fist=(53,20,25,-3,2,2)
    out={}
    if not yun:
        def sword(y,p,z,w,l,wind,step,roll=0):
            return shape(y,p,z,fist,l,wind,step,(w,(1,-.71,.29),(roll,-.98,-.19),(-1,.12,-.08)))
        coil=sword(-44,-6,8,(.435,.265,-.192),seal,.34,-.63,-.15)
        guard=sword(-21,3,5,(.317,.336,-.384),seal,.43,-.22)
        sweep=sword(9,11,-3,(.189,.403,-.529),trail,.96,.91,.1)
        arc=sword(41,10,-9,(.042,.321,-.481),wide,1.07,1.03)
        under=sword(51,6,-8,(.023,.245,-.398),wide,.72,.77,-.19)
        turn=sword(25,2,-6,(.074,.29,-.474),wide,.75,.37)
        climb=sword(-9,7,4,(.216,.421,-.552),trail,.87,-.54)
        side=sword(-41,2,9,(.443,.506,-.309),push,.81,-.81,.17)
        loft=sword(-34,-12,6,(.305,.737,-.141),push,.61,-.58,.26)
        crown=sword(-19,-16,4,(.201,.891,-.111),seal,.34,-.48,.28)
        down=sword(7,13,-4,(.121,.451,-.545),trail,1.06,1.17)
        sink=sword(24,19,-8,(.174,.149,-.411),trail,1.19,1.33)
        low=sword(-8,7,-1,(.211,.221,-.392),seal,.48,.38)
        out["Lunge"]=linked((0,guard),(.105,coil),(.19,sword(-38,-1,5,(.462,.384,-.238),seal,.62,-.31)),(.298,sweep),(.375,arc),(.478,under),(.698,low))
        out["Backcut"]=linked((0,under),(.102,sword(45,4,-9,(.049,.196,-.36),wide,.57,.58)),(.182,turn),(.267,climb),(.364,side),(.483,loft),(.72,guard))
        out["Sunder"]=linked((0,loft),(.126,crown),(.245,sword(-33,-14,5,(.243,.847,-.088),push,.54,-.73)),(.317,loft),(.402,down),(.466,sweep),(.613,sink),(.818,low))
        out["BindYield"]=linked((0,down),(.098,sword(-2,-8,3,(.216,.525,-.375),seal,.77,-.14)),(.244,guard),(.493,coil),(.77,guard),(1.04,low))
        # The free hand checks the opponent, the sword arm winds behind the hip.
        spring=sword(-52,-7,9,(.334,.202,-.119),push,.71,-.82)
        out["SideSlip"]=linked((0,guard),(.106,sword(-57,8,18,(.487,.146,-.205),wide,1.03,-.96)),(.254,spring),(.49,coil),(.74,guard))
        out["Reprise"]=linked((0,coil),(.092,spring),(.153,sword(-22,4,4,(.283,.289,-.311),seal,.78,.25)),(.238,sweep),(.305,down),(.439,arc),(.651,guard))
        # The free palm comes to the sternum under the enemy's grasp.
        trapped=shape(-19,21,-14,fist,palm,.63,-.44,
          ((.382,.115,-.231),(1,-.4,.35),(-.14,-.93,-.23),(-1,.23,-.09)),
          ((-.071,.325,-.235),(-1,-.69,.18),(.82,.38,-.28),(0,.28,.91)))
        out["DrivenBack"]=linked((0,guard),(.104,sword(11,-21,-13,(.326,.48,-.366),wide,1.05,-.72)),(.352,trapped),(.684,shape(-17,26,-12,draw,palm,.86,-.46,None,((-.074,.314,-.206),(-1,-.64,.11),(.91,.46,-.18),(0,.36,1.)))),(.936,trapped),(1.24,low))
        return out
    def cast(y,p,z,hand,arm=trail,wind=.4,step=.28,curl=palm,fingers=(.09,.82,-.37)):
        return shape(y,p,z,curl,arm,wind,step,(hand,(.93,-.66,.25),fingers,(.09,.13,-1)))
    half=cast(-9,1,2,(.255,.29,-.312),seal)
    high_guard=cast(8,-3,-2,(.181,.478,-.429),seal)
    stop=cast(11,-4,-3,(.125,.507,-.498),seal)
    absorb=cast(-8,-11,6,(.147,.431,-.367),draw,.82,-.57)
    coil=cast(-29,-5,8,(.239,.287,-.25),wide,.59,-.62)
    extend=cast(9,2,1,(.175,.385,-.525),trail,.89,.79,palm,(-.09,.11,-1))
    strike=cast(17,7,-4,(.181,.413,-.561),trail,1.04,.98,palm,(.03,.27,-1))
    close=cast(14,3,-4,(.169,.408,-.498),trail,.62,.81,fist,(-.19,.04,-1))
    out["SlipRight"]=linked((0,idle),(.129,half),(.263,cast(9,-2,-3,(.206,.383,-.378),draw)),(.334,cast(24,-8,-9,(.246,.446,-.317),wide,.83,.62)),(.471,cast(27,-4,-5,(.197,.382,-.348),wide,.65,.59)),(.735,half))
    out["SlipLeft"]=linked((0,cast(27,-4,-5,(.197,.382,-.348),wide,.65,.59)),(.131,half),(.226,cast(-17,1,5,(.215,.281,-.319),seal)),(.333,cast(-35,-7,11,(.292,.335,-.224),push,.78,-.6)),(.478,half),(.697,high_guard))
    out["BladeCatch"]=linked((0,half),(.202,high_guard),(.369,stop),(.415,stop),(.527,absorb),(.641,half),(.78,coil),(.978,cast(-11,-1,4,(.204,.35,-.406),wide)),(1.127,extend),(1.221,strike),(1.367,extend),(1.622,half))
    out["AdvancingPalm"]=linked((0,extend),(.16,strike),(.424,extend),(.614,cast(13,1,2,(.186,.435,-.511),trail,.81,.69,(47,15,43,2,0,0),(.1,.04,-1))),(.759,close),(.894,coil),(1.31,half))
    out["CrushPalm"]=linked((0,close),(.12,cast(-28,-4,9,(.225,.271,-.285),wide,.75,-.73,fist)),(.254,strike),(.453,extend),(.78,half))
    out["Thrown"]=linked((0,extend),(.086,pose(14,-21,-11,wide,draw,1.1,-.59)),(.206,pose(24,-14,-15,wide,wide,.88,-.44)),(.397,pose(3,12,4,seal,stand,.58,.41)),(.72,half))
    return out
