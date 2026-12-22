"""Render short stereo one-shots from oscillators and filtered noise."""
import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "art"
RATE = 44100
tau = math.tau

def render(name, stone):
    rng = random.Random(6350 + int(stone))
    frames = bytearray()
    low = middle = 0.0
    for i in range(int(RATE * (0.84 if stone else 0.71))):
        t = i / RATE
        n = rng.uniform(-1, 1)
        middle += 0.39 * (n - middle)
        low += 0.055 * (middle - low)
        f = 58 if stone else 86
        ch = []
        for k in (-1, 1):
            # Body pitch falls rapidly from the transient.
            snap = 1 - math.exp(-t * 69)
            body = math.sin(tau * (f*t + (1.49 if stone else 1.07) * snap))
            val = body * 0.55 * math.exp(-t * 10)
            val += (middle - low) * 0.61 * math.exp(-t * (27 if stone else 18))
            val += low * 0.87 * math.exp(-t * 7)
            for j, pitch in enumerate((386, 632, 1254, 2218) if stone else (966, 1543, 2316, 3580)):
                u = t - 0.0029*j - 0.001*k
                if u < 0: continue
                tone = math.sin(tau * (pitch * (1+k*.002)*u + .071*math.sin(21*u)))
                val += tone * (.18 if stone else .104) * math.exp(-u*((31 if stone else 6.8)+j*2.3))
            for j in range(4):
                age = t - (.026 + j*.033 + k*.004*math.sin(j*3.33))
                if age < 0: continue
                val += math.sin(tau*age*(623+211*j if stone else 1991+372*j)) * .1 * math.exp(-age*47)
            val *= min(1., t*2100)
            ch.append(round(28500*math.tanh(val)))
        frames.extend(struct.pack("<hh", *ch))
    with wave.open(str(ROOT/(name + ".wav")), "wb") as out:
        out.setparams((2,2,RATE,0,"NONE",""))
        out.writeframes(frames)

if __name__ == "__main__":
    render("rain16", False)
    render("lock16", True)
