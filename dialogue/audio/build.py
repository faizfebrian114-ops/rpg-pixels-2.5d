"""Original Rowan sound effects. Run with Python 3 and NumPy. No samples."""
from pathlib import Path
import wave
import numpy as np

rate = 22050
rng = np.random.default_rng(81)


def air(seconds, center, width):
    n = round(seconds * rate)
    freq = np.fft.rfftfreq(n, 1 / rate)
    spectrum = np.fft.rfft(rng.normal(size=n))
    signal = np.fft.irfft(spectrum * np.exp(-0.5 * ((freq-center)/width)**2), n)
    return signal / signal.std()


def pulse(s, at, hz, duration, level, sweep=0, rustle=False):
    t = np.arange(round(duration*rate)) / rate
    carrier = air(duration, hz, hz/2) if rustle else np.sin(2*np.pi*t*(hz+sweep*t))
    envelope = (1-np.exp(-t*600)) * np.exp(-6*t/duration) * np.minimum(1,(duration-t)*150)
    np.add.at(s, (round(at*rate)+np.arange(len(t))) % len(s), carrier*envelope*level)


def write(name, signal):
    with wave.open(str(Path(__file__).with_name(name+'.wav')), 'wb') as f:
        f.setparams((1,2,rate,0,'NONE','not compressed'))
        f.writeframes((signal * (27000/max(abs(signal)))).astype('<i2').tobytes())


for name, freq, decay in [('open',540,.42),('advance',410,.09),('hover',880,.065),
                          ('choose',670,.26),('bond',990,.95)]:
    s = np.zeros(round(rate*(decay+.12)))
    pulse(s,0,1600,.085,.08,rustle=True)
    pulse(s,.008,freq,decay,1)
    pulse(s,.009,freq*2.04,decay*.48,.16)
    if name in ('open','bond','choose'):
        pulse(s,.065,freq*1.503,decay,.5)
    write(name,s)

for room in ('chapel','watch','lab'):
    s = air(12,220,95)*.19 + air(12,830,360)*.045
    if room=='chapel':
        s += air(12,450,6)*.065
        for at in (1.4,8.2):
            for ratio, gain in ((1,1),(2.02,.35),(2.72,.18)):
                pulse(s,at,327*ratio,4.5,gain)
    elif room=='watch':
        for at in rng.uniform(0,12,95):
            pulse(s,at,1250,.06,.24,rustle=True)
        for at in (1.7,2.05,7.8,8.3):
            pulse(s,at,174,.24,.84)
            pulse(s,at,1386,.42,.35)
    else:
        for at in rng.uniform(0,12,38):
            pulse(s,at,rng.uniform(270,840),.16,.69,1700)
        for at in (2.1,6.5,10.2):
            pulse(s,at,1550,.76,.42)
    write(room,s)
