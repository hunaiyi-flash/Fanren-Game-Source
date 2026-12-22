"""Offline blade transients, ringing guard, palm and final sword. Run from any directory."""
from pathlib import Path
import wave
import numpy as np

hz = 44100
rng = np.random.default_rng(5712)
def make(name, length, register, body, ring):
    t = np.arange(round(hz * length))/hz
    def tone(start, end, bend):
        return np.sin(2*np.pi*(end*t + (start-end)*(1-np.exp(-t*bend))/bend))
    def env(decay, delay=0., attack=.0007):
        a=np.maximum(0,t-delay)
        return np.exp(-a/decay)*(1-np.exp(-a/attack))
    def air(width):
        return np.convolve(rng.normal(size=len(t)), np.ones(width)/np.sqrt(width), 'same')
    weight = body*tone(246,55*register,49)*env(.095)+.18*air(29)*env(.042)
    click = .18*air(2)*env(.018)+.22*tone(4715,1017,89)*env(.023,.006)
    out = []
    for side in (-1,1):
        bell = sum(tone(f*1.06,f*(1+side*.00062),128)*env(ring/(1+i*.28),i*.002)*.092/(1+i*.22)
                   for i,f in enumerate(register*np.array([964,1467,2182,2943,3915,5356])))
        y=weight+click+bell
        if name=='bind12':
            y+=.34*tone(2780,1998,87)*env(.066)+.15*air(4)*env(.031,.027)
            y+=.12*tone(880,1320,6)*env(.36,.079,.06)
        if name=='palm12':
            y=weight*.66+.37*air(32)*env(.16,0,.017)+.13*tone(998,196,7)*env(.27)
            for k in range(4):
                y+=.051*tone(1120+k*83,433+k*31,4)*env(.29,k*.018,.041)
        if name=='fall12':
            y+=.7*tone(62,32,5)*env(.43,.005,.016)+.31*air(83)*env(.46,0,.02)
            for i in range(31):
                delay=rng.uniform(.012,.63)
                y+=.066*(air(10)+tone(rng.uniform(310,1741),170,3))*env(.064,delay)
        # Short reflections arrive from the opposite side of the valley.
        for sec, gain in ((.05+.004*side,.23),(.109-.013*side,.14),(.172,.08)):
            n=int(hz*sec)
            y[n:]+=gain*y[:-n].copy()
        out.append(y*np.minimum(1.,(length-t)*19))
    x=np.tanh(np.array(out).T*1.25)
    with wave.open(str(Path(__file__).resolve().parents[1]/'art'/(name+'.wav')),'wb') as f:
        f.setparams((2,2,hz,len(x),'NONE','NONE'))
        f.writeframes((x*(28600/np.max(abs(x)))).astype('<i2').tobytes())
for spec in [('nick12',.59,1.32,.39,.112),('chop12',.66,.89,.58,.153),
             ('bind12',1.34,1.18,.46,.48),('break12',1.09,.72,.75,.235),
             ('palm12',1.08,1.04,.7,.26),('fall12',2.15,.57,.94,.76)]:
    make(*spec)
