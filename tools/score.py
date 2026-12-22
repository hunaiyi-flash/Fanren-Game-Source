"""Original stereo cues. Uses synthetic sound throughout."""
import wave
from pathlib import Path
import numpy as np
rng=np.random.default_rng(205)
R=44100
root=Path(__file__).resolve().parents[1]
def seconds(n): return np.arange(round(R*n))/R
def taper(x,b=.008,e=.04):
    a=np.arange(len(x))/R
    w=np.clip(np.minimum(a/b,(a[-1]-a)/e),0,1)
    return x*(.5-.5*np.cos(np.pi*w)).reshape((-1,)+(1,)*(x.ndim-1))
def filter_sound(x,lo,hi):
    f=np.fft.rfftfreq(len(x),1/R)
    filt=(1+(lo/np.maximum(1,f))**6)**-.5/(1+(f/hi)**6)**.5
    return np.fft.irfft(np.fft.rfft(x,axis=0)*filt.reshape((-1,)+(1,)*(x.ndim-1)),n=len(x),axis=0)
def normalize(v): return v/(np.max(abs(v))+.0000001)
def take(a,b,k=1,lo=65,hi=11500):
    # Make a short noisy transient of the same length as the requested accent.
    t=seconds((b-a)/k)
    f=70+80*(a%1)
    mono=np.sin(2*np.pi*(t*f+.9*(1-np.exp(-t*27))))*np.exp(-t*18)
    x=mono[:,None]+rng.standard_normal((len(t),2))*.56*np.exp(-t[:,None]*6)
    return normalize(taper(filter_sound(taper(x),lo,hi),.008,.08))
def air(d,lo,hi,peak=.2):
    t=seconds(d)
    noise=filter_sound(rng.standard_normal(len(t)),lo,hi)
    edge=t/d-peak
    return normalize(noise*np.exp(-np.abs(edge/np.where(edge<0,peak,1-peak))**2.3*5))
def note(f,d,decay=3.,attack=.003,bend=0,rate=10):
    t=seconds(d)
    return taper(np.sin(2*np.pi*(t*f+bend*(1-np.exp(-rate*t))/rate))*np.exp(-decay*t),attack,.083)
def bell(f,d):
    return normalize(sum(note(f*m,d,1.9+m*.84,.002,7)*m**-1.3 for m in [1,1.006,1.48,2.631,3.774,5.82]))
def slam(depth=.9):
    return note(49*depth,1.3,6,.004,144,39)+air(1.3,49,142,.047)*.71
def mix(dst,t,s,g,pan=0.):
    n=int(t*R)
    count=min(len(dst)-n,len(s))
    if count<=0:return
    p=np.array([1-min(0.92,max(0.,pan)),1-min(.92,max(0.,-pan))])
    x=s[:count]
    dst[n:n+count]+=g*p*(x[:,None] if x.ndim==1 else x)
def begin(n):
    global track
    track=np.zeros((round(n*R),2))
def layer(*a): mix(track,*a)
def write(name,level=.84,wet=.16):
    x=track.copy()
    n=1<<int(np.ceil(np.log2(len(x)+R)))
    for i in range(2):
        t=seconds(.92)
        ir=filter_sound(rng.normal(size=len(t)),130,5100)*np.exp(-t*6)*np.clip((t-.024)*360,0,1)
        ir/=np.linalg.norm(ir)
        for tm,amp in [(0.041,.55),(.073,.31),(.133,.37),(.219,.26)]:ir[int((tm+i*.007)*R)]+=amp
        x[:,i]+=np.fft.irfft(np.fft.rfft(x[:,i],n)*np.fft.rfft(ir,n),n)[:len(x)]*wet
    x=taper(np.tanh(normalize(x)*1.46),.002,.1)
    x=normalize(x)*level
    with wave.open(str(root/'art'/(name+'.wav')),'wb') as f:
        f.setparams((2,2,R,0,'NONE',''))
        f.writeframes((32767*x).astype('<i2').tobytes())

for j,(name,f) in enumerate([('blade',828),('sweep',1066),('lance',578)]):
    begin(1.08)
    side=(-1)**j*.61
    layer(.0,air(.31,275,1600,.32),.83,side)
    layer(.023,air(.34,2400,9310,.29),.5,-side)
    layer(.031,note(f*.77,.64,8,.059,1045,14),.076,side)
    layer(.071,take(2.17,2.54,1.3-j*.18,340,9100),.39,-side)
    layer(.088,bell(f,.8),.135)
    if j==2: layer(.05,air(.39,70,295,.33),.78)
    write(name,.55 if j!=2 else .66)
for j,name in enumerate(['hit','nick','cleave','counter']):
    begin(1.64)
    layer(.0,take(7.76,8.41,[1.78,1.61,1.24,.9][j],120 if j<2 else 45),.5)
    layer(.004,air(.135,1690,10110,.072),.56)
    layer(.009,note(117-j*16,.35,18,.005,121,45),.79)
    layer(.016,bell([1219,1622,728,982][j],.98),.134)
    if j>=2:
        layer(.014,slam(),.71)
        layer(.047,take(10.75,11.67,1.21,200),.45)
    if j==3: layer(.09,bell(1318,1.4),.37)
    write(name,[.62,.61,.85,.96][j])
begin(2.13)
for j in range(13):
    t=j*.042
    layer(t,air(.45,345+j*61,6410,.28),.53,(-1)**j*.63)
    layer(t,note(513+j*31,.46,9,.049,1340,11),.084)
layer(.0,take(3.55,4.48,1.15),.71)
layer(.44,take(8.49,9.06,.91),.79)
layer(.54,slam(.86),.88)
write('rain')
begin(2.61)
for j in range(40):
    t=rng.uniform(.012,.47)
    layer(t,bell(float(rng.choice([1175,1320,1760,1975,2350,2640]))*rng.uniform(.96,1.04),1.35),.13,rng.uniform(-.8,.8))
    layer(t,air(.071,2600,11500,.042),.24)
layer(.0,air(.67,1760,10610,.29),.76)
layer(.08,take(3.42,4.27,1.42,540),.73)
layer(.149,note(77,.7,5,.016,139),.43)
write('ice',.79,.28)
def thunder(name,base):
    begin(3.3)
    layer(.0,take(base[0],base[1],.92,36),.91)
    for j in range(9):
        layer(.03+j*j*.004,air(.19,380,11600,.024),.44,(-1)**j*.43)
    layer(.061,slam(.86),.81)
    layer(.157,air(2.4,37,131,.084),1.)
    layer(.32,take(.14,.94,.71,45,745),.44,.25)
    layer(.37,air(2.3,86,560,.07),.34,-.39)
    write(name,.96,.23)
thunder('volt',(6.38,7.56))
thunder('explode',(.014,1.28))
thunder('open',(10.69,11.73))
begin(1.55)
layer(.0,take(3.57,4.54,1.19),.76)
layer(.019,air(.63,91,519,.24),.72,-.55)
layer(.11,air(.63,371,4931,.27),.62,.61)
layer(.14,note(100,.41,8,.019,854,27),.29)
write('dash')
begin(2.01)
layer(.0,take(1.35,2.15,.9),.75)
layer(.052,slam(1.15),.86)
layer(.07,air(.92,75,1308,.07),.71)
layer(.18,take(6.82,7.45,.85),.41)
write('strike',.9)
begin(1.42)
layer(.0,air(.98,77,392,.72),.41)
layer(.018,take(5.35,6.36,1.33,154,4100),.64)
for k in [0.,.218]:
    layer(k,note(134,.47,7,.023,-42,17),.39)
    layer(k,bell(395,.41),.22)
write('warn',.72)
for name,start in [('found',586.),('exit',293.)]:
    begin(3.)
    for i,m in enumerate([1.,1.5,2.,2.25]):
        layer(i*.117,bell(start*m,1.93),.39,(-1)**i*.37)
    layer(.01,air(2.15,145,1186,.36),.37)
    if name=='exit': layer(.21,slam(),.48)
    write(name,.73,.35)
# Quiet continuous bed under the duel. Different cuts of the wind go to the sides.
begin(23.5)
for side in [-1,1]:
    layer(0.,air(23.5,64,315,.43+side*.21),.59,side*.81)
    layer(0.,air(23.5,490,2540,.53-side*.22),.17,side*.73)
write('wind',.42,.20)
for name,f,speed in [('wing',240,0.22),('gather',720,0.65),('volley',1190,0.06),('break',180,0.05)]:
    begin(1.85)
    layer(.0,air(1.4,150,4700,speed),.52)
    if name=='break':layer(.015,slam(),.85)
    for j,m in enumerate([1,1.5,2,2.5]):
        layer(.02+j*.067,bell(f*m,1.46),.28/(1+.3*j),(-1)**j*.62)
    write(name,.78,.21)
