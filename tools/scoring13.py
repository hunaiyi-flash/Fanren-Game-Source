"""Stereo phase cues for the answering palm, coils and the descent."""
import numpy as np
import wave
from pathlib import Path
hz=44100
rng=np.random.default_rng(1357)
for name,span in [('pressure13',1.24),('pull13',1.12),('fracture13',.91),('roar13',2.02),('sky13',4.27)]:
    t=np.arange(round(span*hz))/hz
    def note(f):return np.sin(2*np.pi*np.cumsum(f+0*t)/hz)
    def hiss(n):return np.convolve(rng.normal(size=len(t)),np.ones(n)/np.sqrt(n),'same')
    def env(at,rise,decay):
        q=np.maximum(t-at,0)
        return (1-np.exp(-q/rise))*np.exp(-q/decay)
    channels=[]
    for k in [-1,1]:
        if name=='pressure13':
            x=(.16*hiss(79)+.17*note(38+101*t**2))*env(.036,.16,.83)
            x+=.118*note(503+122*t**3+k*1.1)*env(.137,.104,.483)
            for i in range(14):x+=.029*hiss(13)*env(.138+i*.046,.004,.102)
        if name=='pull13':
            x=(.17*hiss(97)+.1*note(97-39*t)+.064*note(211+14*np.sin(26*t)))*env(0,.034,.81)
            for i in range(7):
                x+=(.14*hiss(19)+.084*note(718+45*i+182*t*t))*env(.031+i*.099+k*.013*(-1)**i,.019,.083)
        if name=='fracture13':
            x=(.43*note(43+291*np.exp(-57*t))+.25*hiss(27))*env(0,.003,.192)
            for i in range(26):x+=.092*(hiss(3)+note(1953+74*i))*env(.004+rng.random()**3*.281,.001,.034)
        if name=='roar13':
            base=47+34*np.sin(np.clip((t-.09)/1.46,0,1)*np.pi)+3.4*np.sin(43*t)+1.59*hiss(103)
            x=.11*hiss(61)*env(.016,.12,.79)
            for i in range(1,19):
                x+=note(base*(i+.008*k*i))*env(.18,.146,.64)*(.35+.66*np.sin(7*t)**2)/i**.79
            x+=hiss(16)*.21*env(.73,.089,.33)+hiss(63)*.22*env(1.21,.16,.4)
        if name=='sky13':
            x=.082*hiss(91)*env(.46,.61,1.36)
            for j in range(36):
                dt=.94+j*.047+.033*np.sin(j*1.31)*k
                f=[391.99,440,523.25,587.33,659.25,784][j%6]*[1,1.5,2][j%3]
                x+=env(dt,.004,.133)*(.052*note(f*(1+k*.002)+72*np.exp(-25*np.maximum(t-dt,0)))+.022*hiss(6))
            x+=.3*note(42+18*t)*env(2.21,.49,.44)+.19*hiss(57)*env(2.704,.213,.32)
        channels.append(x*np.clip((span-t)*12,0,1))
    x=np.tanh(np.array(channels).T)
    with wave.open(str(Path(__file__).resolve().parents[1]/'art'/(name+'.wav')),'wb') as f:
        f.setparams((2,2,hz,len(x),'NONE','NONE'))
        f.writeframes((x*((19700 if name=='sky13' else 25200)/np.max(abs(x)))).astype('<i2').tobytes())
