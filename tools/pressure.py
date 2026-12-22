"""Generate air pressure and the short double swish of a broad silk sleeve."""
import numpy as np
from pathlib import Path
import wave
rate=44100
rng=np.random.default_rng(730)
t=np.arange(int(.86*rate))/rate
def rush(mid,width,lo,hi):
    f=np.fft.rfftfreq(t.size,1/rate)
    a=rng.standard_normal(len(t))
    signal=np.fft.irfft(np.fft.rfft(a)*(1.-np.exp(-(f/lo)**2))*np.exp(-(f/hi)**2),n=t.size)
    return (signal/signal.std())*np.exp(-((t-mid)/width)**2)
def save(key,parts,volume):
    stereo=np.stack(parts,axis=1)
    for delay,ratio in [(777,.19),(1577,.13),(3191,.1),(5670,.08)]:
        stereo[delay:]+=stereo[:-delay,::-1]*ratio
    stereo=np.tanh(stereo)*np.clip(t[:,None]*260,0,1)*np.clip((.849-t[:,None])*15,0,1)
    with wave.open(str(Path(__file__).resolve().parents[1]/'art'/(key+'.wav')),'wb') as out:
        out.setparams((2,2,rate,0,'NONE',''))
        out.writeframes(np.int16(stereo*volume/abs(stereo).max()*32760).astype('<i2').tobytes())
boom=np.sin(2*np.pi*(54*t+3.45*(1-np.exp(-t*36))))*.79*np.exp(-13*t)
air=rush(.055,.055,78,371)*.235
save('pressure',[boom+air+rush(.018,.017,194,1750)*.119+rush(.172,.137,95,483)*.073 for _ in range(2)],.85)
base=rush(.064,.04,370,2181)*.17+rush(.035,.028,331,5090)*.044
save('satin',[base+rush(.122+i*.023,.072,280,1250)*.093+rush(.139,.024,1020,7802)*.036+rush(.22,.131,142,532)*.049 for i in range(2)],.68)
