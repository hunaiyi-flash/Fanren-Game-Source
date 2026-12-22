"""Run once with Python 3 to rebuild the monophonic sound bank."""
from pathlib import Path
import wave, random, math, array
rng=random.Random(205)
root=Path(__file__).resolve().parents[1]/'art'
rate=24000
def effect(label,length,start,end,hiss,vol=.58):
    data=array.array('h')
    phase=smooth=soft=0
    for i in range(int(length*rate)):
        t=i/rate
        u=t/length
        freq=start*(end/start)**(u**.58)
        phase+=math.tau*freq/rate
        env=min(1,t*120)*math.exp(-3.3*u)*(1-u**5)
        raw=rng.uniform(-1,1)
        smooth=.86*smooth+.14*raw
        soft=.977*soft+.023*raw
        noise=(soft*8+smooth*1.1+raw*.09) if start<400 else smooth*2+raw*.36
        w=math.sin(phase)+.39*math.sin(1.994*phase)+.24*math.sin(phase*3.08)
        sample=(w*(1-hiss)+noise*hiss)*env
        if label in ('volt','open','explode','strike'):
            sample+=.35*math.exp(-t*6)*math.sin(phase*.44)+raw*max(0,1-14*t)*.4
        data.append(int(vol*24500*math.tanh(sample)))
    for j in range(2350,len(data)):
        data[j]=int(.85*data[j]+.23*data[j-2350])
    with wave.open(str(root/(label+'.wav')),'wb') as stream:
        stream.setparams((1,2,rate,0,'NONE',''))
        stream.writeframes(data.tobytes())
for a in [('blade',.42,2200,490,.68,.43),('volt',1.08,251,48,.78),('ice',1.4,1450,1380,.17,.41),('dash',.79,910,91,.85),('rain',1.29,1850,210,.77),('strike',.81,170,31,.68),('explode',2,134,29,.85,.86),('warn',.86,99,320,.15,.34),('found',1.55,664,658,.06,.45),('open',1.8,330,71,.65,.85),('exit',2.2,441,442,.08,.54)]:
    effect(*a)
