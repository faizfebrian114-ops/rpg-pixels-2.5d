"""Rowan outdoor ambience, procedural mono loops. Regenerate with Python and NumPy."""
import wave
from pathlib import Path
import numpy as np

rate = 22050
n = rate * 18
rng = np.random.default_rng(930)
t = np.arange(n)/rate
freq = np.fft.rfftfreq(n, 1/rate)

def noise(center, spread):
    spectrum = np.fft.rfft(rng.normal(size=n))
    s = np.fft.irfft(spectrum*np.exp(-.5*((freq-center)/spread)**2))
    return s/s.std()

rain = noise(2400, 2000)*.24 + noise(610,400)*.16
for k in range(4600):
    scale = rng.uniform(600, 6200)
    x = t[:750]
    pulse = np.exp(-x*170)*np.sin(2*np.pi*scale*x*(1+4*x))
    np.add.at(rain, (rng.integers(n)+np.arange(len(x)))%n, pulse*rng.uniform(.1,1.7))
wind = noise(240,135)*(.55+.15*np.sin(2*np.pi*t/6)+.13*np.sin(2*np.pi*t/9))
rumble = noise(73,30)
for at in (3,12):
    dt = np.maximum(0,t-at)
    wind += rumble*(1-np.exp(-dt*21))*np.exp(-dt*1.1)*3.0
mist = noise(390,190)*.4 + noise(820,65)*(.12+.08*np.cos(t*np.pi/3))
for name, s in [('rain',rain),('mist',mist),('storm',wind)]:
    with wave.open(str(Path(__file__).with_name(name+'.wav')), 'wb') as out:
        out.setparams((1,2,rate,0,'NONE',''))
        out.writeframes((s*(27500/max(abs(s)))).astype('<i2').tobytes())
