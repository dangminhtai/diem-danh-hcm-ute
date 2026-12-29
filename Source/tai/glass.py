"""Deterministic window shatter, individual fragments ringing and dropping on tile."""
import numpy as np
from pathlib import Path
from scipy import signal
import subprocess
sr=48000
rng=np.random.default_rng(2415)
t=np.arange(2*sr)/sr
samples=rng.normal(size=len(t))
x=signal.sosfilt(signal.butter(3,(1300,11800),fs=sr,output="sos",btype="bandpass"),samples)*np.exp(-17*t)
x+=samples*np.exp(-97*t)*1.93
for k in range(187):
    pos=int(sr*rng.uniform(.012,.193)) if k<47 else int(sr*(.34+rng.exponential(.243)))
    if pos>len(x):continue
    size=min(len(x)-pos,int(sr*.302))
    d=t[:size]
    hz=rng.uniform(1450,7680)
    amp=rng.uniform(.029,.306)*np.exp(-1.1*pos/sr)
    x[pos:pos+size]+=amp*np.exp(-rng.uniform(18,57)*d)*(np.sin(2*np.pi*d*hz)+.46*np.cos(2*np.pi*d*hz*1.67)+.46*rng.normal(size=size)*np.exp(-374*d))
x=.87*np.tanh(x*.742)
x[:34]*=np.linspace(0,1,34)
x[-500:]*=np.linspace(1,0,500)
subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(sr),'-ac','1','-i','pipe:0','-c:a','libvorbis','-q:a','6',str(Path(__file__).resolve().parents[2]/'Photorealistic/Game/Audio/glass_break.ogg')],input=x.astype('<f4').tobytes(),check=True)
