"""Stereo transients and tails, fully synthesised with a fixed seed."""
from pathlib import Path
import numpy as np, wave
out=Path(__file__).resolve().parents[1]/'art'
rng=np.random.default_rng(575)
sr=44100
for name,length,base,metal,depth in [('gong',2.16,155,1,.77),('silks',1.33,528,.27,.24),('punch',.82,77,.24,1.),('grasp',1.67,103,.59,.78),('chime',1.85,660,1,.11),('stone',.48,134,.65,.94),('mirror',1.16,392,.87,.32)]:
    t=np.arange(round(length*sr))/sr
    T=t/length
    cols=[]
    for side in [-1,1]:
        noise=rng.standard_normal(len(t))
        def smear(N):return np.convolve(noise,np.ones(N)/N**.5,'same')
        def tone(freq):return np.sin(np.cumsum(2*np.pi*freq/sr))
        d=0.23 if name in ['silks','grasp'] else .024
        v=np.maximum(0,t-d)
        x=.37*depth*tone(39+135*np.exp(-27*v))*np.exp(-v*8.)*(t>=d)
        x+=.105*smear(93)*np.exp(-((t-d-.05)/.131)**2)
        x+=.048*smear(13)*np.exp(-((t-d-.028)/.077)**2)
        for j,h in enumerate([1,1.499,2.013,2.64,3.018,4.75,6.2,8.31]):
            ring=tone(base*h*(1+.0029*side+.015*np.exp(-v*12)+.0011*np.sin(t*16)))
            x+=metal*.26*ring*(t>d)*np.exp(-T*(3+j*.414))/(1+.44*j)
        if name in ['silks','grasp','mirror']:
            for j in range(5):
                a=.085*j+.04*side
                x+=.035*smear(4+j)*np.exp(-((t-a-.11)/.14)**2)
                x+=.042*tone((base*2.3+311*j)*(1.32-T*.63))*np.exp(-((t-a-.26)/.168)**2)
        for z in [91,154,248]:
            k=int(sr*(z+side*12)/1000)
            x[k:]+=x[:-k]*.16
        cols.append(x*np.minimum(1,t*161)*np.minimum(1,(1.-T)*10))
    data=np.stack(cols,1)
    with wave.open(str(out/(name+'.wav')),'wb') as w:
        w.setparams((2,2,sr,len(t),'NONE',''))
        w.writeframes((data/np.max(abs(data))*23410).astype('<i2').tobytes())
