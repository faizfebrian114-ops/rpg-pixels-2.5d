"""Synthesize two looping outdoor sound beds. Python 3 and NumPy, no samples."""
from pathlib import Path
import wave
import numpy as np

rate = 22050
rng = np.random.default_rng(92)
n = rate * 16
f = np.fft.rfftfreq(n, 1/rate)
for night in [False, True]:
    noise = np.fft.rfft(rng.normal(size=n))
    breeze = np.fft.irfft(noise * np.exp(-0.5*((f-400)/260)**2))
    signal = breeze / breeze.std() * (.13+.045*np.sin(np.arange(n)*2*np.pi*3/n))
    for at in rng.uniform(0,16,28 if night else 14):
        base = rng.uniform(2900,3400) if night else rng.uniform(1500,2300)
        for j in range(int(rng.integers(3,7 if night else 4))):
            length = .046 if night else rng.uniform(.085,.19)
            t = np.arange(round(rate*length))/rate
            slope = 340 if night else rng.uniform(-2500,2000)
            freq = base if night else base + rng.uniform(-170,260)
            chirp = np.sin(2*np.pi*t*(freq+t*slope))*np.sin(np.pi*t/length)**2
            offset = int((at+j*(.074 if night else .25))*rate)
            np.add.at(signal,(offset+np.arange(len(t)))%n,chirp*(.20 if night else .30))
    with wave.open(str(Path(__file__).with_name("crickets.wav" if night else "birds.wav")), "wb") as out:
        out.setparams((1,2,rate,0,"NONE",""))
        out.writeframes((signal*(26000/max(abs(signal)))).astype("<i2").tobytes())
