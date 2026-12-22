"""Offline two-bone arm solver for the flower-field duel. Positions relative to chest pivot in bind space."""
from math import atan2, asin, degrees, sqrt
import numpy as np
from tailor import pose, polish, bones, idle, hover, stand, trail, wide, push, high, draw, seal

def norm(v):
    return v / max(np.linalg.norm(v),1e-8)

def frame(axis, pole):
    a=norm(np.array(axis,dtype=float))
    b=norm(np.cross(a,pole))
    return np.column_stack((a,b,np.cross(a,b)))

def euler(m):
    # glTF generator uses YXZ, the order used by the game.
    return tuple(map(degrees,(asin(np.clip(-m[1,2],-1,1)),atan2(m[0,2],m[2,2]),atan2(m[1,0],m[1,1]))))

def reach(q, side, spec):
    if not spec:return
    k=1 if side=="R" else -1
    wrist, pole, fingertips, inward=spec
    base=bones['Arm'+side]
    upper=bones['Elbow'+side]-base
    lower=bones['Wrist'+side]-bones['Elbow'+side]
    ray=wrist-base
    n=norm(ray)
    B,C=np.linalg.norm(upper),np.linalg.norm(lower)
    A=np.clip(np.linalg.norm(ray),.12,B+C-.002)
    d=(A*A+B*B-C*C)/(2*A)
    bend=norm(pole-n*np.dot(pole,n))
    elbow=n*d+sqrt(max(0,B*B-d*d))*bend
    forearm=n*A-elbow
    hinge=norm(np.cross(elbow,forearm))
    r=frame(elbow,hinge) @ frame(upper,[1,0,0]).T
    l=frame(forearm,hinge) @ frame(lower,[1,0,0]).T
    w=frame(fingertips,inward) @ frame([0,-1,0],[-k,0,0]).T
    q['Collar'+side]=(0,0,0)
    q['Arm'+side]=euler(r)
    q['Elbow'+side]=euler(r.T @ l)
    q['Wrist'+side]=euler(l.T @ w)
    q['Silk'+side]=(-46,0,-k*9)

def shape(yaw,pitch,roll,r,l,wind,leg,right=None,left=None):
    q=pose(yaw,pitch,roll,r,l,wind,leg)
    reach(q,'R',right)
    reach(q,'L',left)
    return q

def flowing(keys):
    # Select the equivalent Euler solution nearest the preceding pose.
    frames=[]
    for age,q in keys:
        p=q.copy()
        if frames:
            for name in p:
                if not name.startswith(('Arm','Wrist','Elbow')):continue
                old=np.asarray(frames[-1][1][name])
                a,b,c=p[name]
                options=np.array([[a,b,c],[180-a,b+180,c+180]])
                shift=(options-old+180)%360-180
                p[name]=old+shift[np.argmin((shift*shift).sum(axis=1))]
        frames.append((age,p))
    return polish(frames)

def strokes(cloud):
    fist=(64,20,17,0,0,2)
    palm=(44,18,65,5,-8,3)
    sign=(40,12,97,2,-8,1)
    # Right palm supports the lower light. Two left fingers point across it.
    low=((.154,.207,-.365),(.92,-.64,.32),(-1,.14,-.33),(.12,1,.05))
    top=((-.151,.426,-.359),(-1,-.41,.34),(1,-.08,-.31),(-.1,-1,.11))
    hold=shape(-5,1,2,palm,sign,.31,.63,low,top)
    close=shape(4,6,-1,palm,palm,.4,.86,
        ((.151,.228,-.354),(.97,-.48,.32),(-1,.06,-.22),(0,1,-.08)),
        ((-.148,.411,-.368),(-1,-.51,.28),(1,0,-.27),(0,-1,-.06)))
    sweep=shape(-19,-8,7,palm,sign,.25,.22,
        ((.289,.269,-.319),(.83,-.8,.26),(-.74,.32,-.54),(.1,1,.23)),
        ((-.282,.528,-.331),(-.71,-.45,.2),(.59,.12,-.71),(.03,-1,.14)))
    wings=pose(0,-5,0,(21,81,4,-8,3,3),(21,81,4,-8,3,3),.91,.75)
    relax=pose(-4,-4,1,(12,65,11,-7,11,3),(11,66,13,-9,9,3),.42,.41)
    press=shape(6,-4,-3,palm,palm,.91,.84,
        ((.18,.371,-.485),(.79,-.74,.2),(-.36,-.75,-.53),(-.73,.55,-.51)),
        ((-.18,.386,-.488),(-.8,-.74,.21),(.35,.61,-.52),(.83,-.47,-.54)))
    draw_back=shape(-49,-6,10,fist,push,.29,-.38,
        ((.24,.318,-.151),(.78,-.65,.59),(-.52,0,-1),(-1,.3,.5)))
    punch=shape(15,-11,-4,fist,trail,1.,1.04,
        ((.133,.496,-.512),(.72,-1,.19),(-.25,.25,-1),(-.46,-1,.14)))
    recovery=pose(22,-12,-6,(74,12,29,-12,8,2),trail,.9,1.13)
    def throw(k):
        prep=pose(-28*k,-5,k*4,draw if k==1 else push,push if k==1 else draw,.25,-.3*k)
        strike=pose(19*k,10,-k*4,push if k==1 else trail,trail if k==1 else push,.63,.56*k)
        reach(strike,'R' if k==1 else 'L',((k*.073,.424,-.5),(k*.84,-.83,.28),(-k*.15,.14,-1),(-k,.12,.13)))
        return flowing([(0,hover),(.126,prep),(.23,strike),(.284,strike),(.476,hover)])
    sweepfan=pose(-59,-3,8,draw,high,.28,.41)
    flick=pose(49,6,-9,push,wide,.86,.75)
    siphon=shape(24,-5,-1,trail,palm,.31,.58,None,
        ((-.253,.416,-.486),(-1,-.62,.4),(.03,-.31,-1),(.31,-1,.18)))
    tighten=shape(23,7,-2,trail,fist,.59,.72,None,
        ((-.244,.467,-.51),(-1,-.42,.46),(.06,-.14,-1),(.28,-1,.15)))
    out={
        "Raise":flowing([(0,idle),(.138,sweep),(.291,hold),(.381,close),(.536,wings),(.703,relax),(1.04,idle)]),
        "Seal":flowing([(0,idle),(.173,relax),(.365,sweep),(.582,hold),(.745,close),(.874,press),(1.02,press),(1.237,close),(1.74,hold),(1.99,hover)]),
        "Fist":flowing([(0,hover),(.131,draw_back),(.191,draw_back),(.273,punch),(.329,punch),(.442,recovery),(.727,idle)]),
        "Crush":throw(1),
        "SweepLeft":throw(-1),
        "Fan":flowing([(0,idle),(.227,sweepfan),(.49,pose(-11,-9,6,high,draw,.31,.52)),(.68,flick),(.84,pose(49,6,-11,wide,trail,.72,.45)),(1.12,idle)]),
        "Grip":flowing([(0,idle),(.26,pose(-12,-7,1,trail,seal,.17,.38)),(.592,siphon),(.835,siphon),(.938,tighten),(1.17,tighten),(1.39,idle)])}
    if cloud:
        out.pop("SweepLeft")
        right=((.18,.379,-.47),(.96,-.54,.49),(-.23,.87,-.36),(-.06,-.02,-1))
        left=((- .156,.349,-.481),(-1,-.53,.39),(.18,.94,-.31),(.04,.01,-1))
        guard=shape(3,-4,1,palm,palm,.29,.53,right,left)
        resist=shape(-5,-12,4,palm,palm,.96,.83,
            ((.299,.426,-.442),(.88,-.72,.26),(.12,1,-.16),(.31,.13,-1)),
            ((-.258,.454,-.438),(-.92,-.61,.3),(-.21,.87,-.34),(-.18,.11,-1)))
        repel=pose(4,-10,2,(44,79,8,-6,24,3),(47,76,6,-7,21,3),1.05,.88)
        # Meet Sunder in the upper palm, give ground under load, draw down
        # the blade and release the charged flower with outstretched fingers.
        meet=shape(11,-4,-4,palm,seal,.32,.47,
            ((.148,.523,-.478),(.97,-.56,.38),(-.24,.96,-.11),(.04,.16,-1)))
        yield_arm=shape(17,-13,-6,palm,draw,.83,.88,
            ((.179,.47,-.359),(.81,-.51,.47),(-.14,.84,-.31),(.1,.08,-1)))
        pluck=shape(-41,-1,8,sign,wide,.49,-.32,
            ((.257,.287,-.282),(.86,-.72,.3),(-.29,.45,-1),(.03,1,.2)))
        flare=shape(18,9,-6,palm,trail,1.19,1.08,
            ((.187,.396,-.543),(.75,-.65,.26),(-.17,.64,-.76),(-.1,.05,-1)))
        out["BladeCatch"]=flowing([(0,idle),(.19,sweep),(.32,meet),(.42,meet),(.505,yield_arm),(.622,meet),(.91,pluck),(1.034,pluck),(1.163,flare),(1.309,flare),(1.658,hover)])
        for k,name in [(1,"SlipRight"),(-1,"SlipLeft")]:
            slip=shape(24*k,-9,-11*k,draw if k>0 else wide,wide if k>0 else draw,.86,.52*k)
            out[name]=flowing([(0,idle),(.076,slip),(.146,slip),(.38,hover)])
        out["Ward"]=flowing([(0,idle),(.19,pose(-35,-3,6,seal,draw,.25,.2)),(.4,guard),(.59,resist),(.82,guard),(.95,resist),(1.53,guard),(2.14,resist),(2.66,guard),(3.41,resist),(3.87,guard),(4.32,resist)])
        out["Reject"]=flowing([(0,resist),(.136,close),(.27,repel),(.51,wings),(.94,idle)])
        out["Siphon"]=flowing([(0,idle),(.29,pose(-24,-7,4,draw,stand,.24,.34)),(.56,shape(-24,-4,0,palm,trail,.36,.69,right)),(.91,shape(-24,1,-2,fist,trail,.55,.8,right)),(1.22,pose(-34,2,0,draw,trail,.38,.31)),(1.59,idle)])
    else:
        def sword(y,p,z,hand,arm,drive,leg):
            return shape(y,p,z,fist,arm,drive,leg,(hand,(1,-.8,.18),(-.12,-.97,-.23),(-1,.23,-.09)))
        ready=sword(-48,-7,6,(.372,.282,-.161),seal,.32,-.59)
        back=sword(54,11,-12,(.016,.305,-.436),wide,1.,.89)
        cut=sword(17,17,-6,(.105,.367,-.545),trail,1.33,1.17)
        highcut=sword(-37,-15,3,(.284,.847,-.178),push,.47,-.67)
        finish=sword(21,21,-6,(.175,.136,-.48),trail,1.24,1.32)
        out["Lunge"]=flowing([(0,hover),(.12,ready),(.21,ready),(.302,cut),(.338,cut),(.438,back),(.64,hover)])
        out["Backcut"]=flowing([(0,back),(.145,back),(.255,cut),(.289,cut),(.392,sword(-48,4,8,(.516,.414,-.25),wide,1.13,.7)),(.59,ready)])
        out["Sunder"]=flowing([(0,ready),(.176,highcut),(.307,highcut),(.402,cut),(.462,cut),(.573,finish),(.665,finish),(.83,hover)])
        # Counter-thrust: recover on the back foot, rotate from the waist,
        # push the grip along the sternum line and let the arm recoil.
        chamber=sword(-39,1,7,(.283,.301,-.196),seal,.42,-.58)
        pierce=sword(13,12,-5,(.138,.401,-.553),trail,1.36,1.21)
        out["Reprise"]=flowing([(0,hover),(.095,chamber),(.144,chamber),(.237,pierce),(.315,pierce),(.47,back),(.683,ready)])
        sky=sword(-9,-13,-4,(.165,.937,-.135),high,1.,.72)
        channel=pose(-23,-13,4,(145,18,14,-7,0,2),wide,1.16,.72)
        out["Ascend"]=flowing([(0,idle),(.42,ready),(.63,close),(.84,close),(1.16,sky),(1.46,channel),(2.52,sky),(2.88,highcut),(3.016,cut),(3.224,finish),(3.64,finish),(4.18,hover)])
        out["Seal"]=flowing([(0,hover),(.164,relax),(.388,sweep),(.577,hold),(.746,close),(.832,close),(.912,press),(1.05,press),(1.158,hold),(1.207,hold),(1.303,press),(1.442,press),(1.94,hold),(2.3,hover)])
        out["Fist"]=flowing([(0,hover),(.194,draw_back),(.346,draw_back),(.461,punch),(.55,punch),(.673,recovery),(1.13,idle)])
    return out
