"""Three original layered transients for the gold seal, shatter and flower wave."""
import numpy as np
from pathlib import Path
import wave
rng=np.random.default_rng(81357)
rate=44100
for key,seconds in (("clasp",1.66),("splinter",1.59),("blossom",1.81),("jiao",2.13),("gathering",3.46),("heavens",2.42)):
    count=int(rate*seconds)
    t=np.arange(count)/rate
    tracks=[]
    for k in [-1,1]:
        def env(start,attack,decay):
            x=np.maximum(t-start,0)
            return (1-np.exp(-x/attack))*np.exp(-x/decay)
        def tone(hz):
            return np.sin(2*np.pi*np.cumsum(hz*np.ones(count))/rate)
        def gust(width):
            return np.convolve(rng.standard_normal(count),np.ones(width)/width**.5,'same')
        if key=="clasp":
            track=.51*tone(49+131*np.exp(-t*34))*env(0,.005,.34)
            track+=.26*gust(103)*env(.014,.012,.27)
            for j in range(6):
                at=.012+j*.032+k*.006*(-1)**j
                track+=(.147*gust(5)+.26*tone(178+6*j)+.214*tone(321+j*46))*env(at,.001,.045)
            for f in (294,441,587,883,1316,1761):
                track+=.05*tone(f*(1+k*.0015)+3*np.sin(t*23))*env(.034,.064,.55)
        if key=="splinter":
            track=.49*tone(55+284*np.exp(-t*21))*env(0,.003,.17)
            track+=.21*gust(28)*env(.037,.004,.27)
            for j in range(43):
                at=.019+rng.random()**1.8*.59
                track+=(.07*gust(3)+.12*tone(rng.uniform(379,2132)))*env(at,.0004,.039)
        if key=="blossom":
            track=.2*gust(98)*env(.01,.062,.36)+.22*tone(45+58*np.exp(-t*11))*env(0,.018,.35)
            for j in range(9):
                at=j*.047+.022*k*(-1)**j
                track+=(.046*gust(6)+.042*tone((698.+j*81.3)*(.89+.22*np.sin(5*t+k*.16))))*env(at,.067,.31)
            track+=.047*tone(878.+np.sin(17*t)*4.4)*env(.13,.245,.47)
        if key=="jiao":
            base=53+43*np.sin(np.minimum(1,t/1.64)*np.pi)+3.2*np.sin(50*t)
            track=.36*gust(44)*env(.07,.18,.71)+.15*gust(9)*env(.55,.05,.63)
            for j in range(1,12):
                track+=.26*tone(base*j*(1+.003*k))*env(.064,.234,.83)/j**.84
            track+=.25*tone(68+366*np.exp(-13*t))*env(.318,.007,.24)
        if key=="gathering":
            track=.29*gust(123)*env(.07,.32,1.33)
            for j in range(23):
                f=220*[1,1.125,1.5,1.68,2,3][j%6]*(1+j//6)
                track+=.071*tone(f*(1+.001*k+.05*np.sin(t*3.2)*np.exp(-t*3.2)))*env(.08+j*.104,.08,.64)
            track+=.13*gust(14)*env(1.89,.47,.93)
        if key=="heavens":
            track=.4*gust(9)*env(0,.08,.13)+.4*gust(57)*env(.293,.023,.62)
            track+=.59*tone(41+265*np.exp(-12*np.maximum(.0,t-.39)))*env(.39,.004,.49)
            for f in (294,588,1174,1760,2240):
                track+=.079*tone(f*(1+k*.001))*env(.36,.015,.63)
        for lag in (.057,.116,.176):
            n=int(rate*(lag+k*.006))
            track[n:]+=track[:-n]*.143
        tracks.append(track*np.minimum(1,(seconds-t)*6.))
    data=np.stack(tracks,axis=1)
    with wave.open(str(Path(__file__).resolve().parents[1]/"art"/(key+".wav")),"wb") as f:
        f.setparams((2,2,rate,len(t),'NONE',''))
        f.writeframes((np.tanh(data*1.19)*27000).astype("<i2").tobytes())
