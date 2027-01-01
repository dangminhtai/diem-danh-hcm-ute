"""Short non-musical contact sounds, repeatable with numpy and ffmpeg."""
from pathlib import Path
import subprocess
import numpy as np

rng = np.random.default_rng(401)
root = Path(__file__).resolve().parents[1] / 'Game' / 'Audio'
rate = 44100
t = np.arange(rate)/rate
noise = rng.normal(size=rate)


def save(name, wave, length):
    x = wave[:int(length*rate)]
    x[-240:] *= np.linspace(1, 0, 240)
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-f', 'f32le',
                    '-ar', str(rate), '-ac', '1', '-i', '-', '-c:a', 'libvorbis',
                    '-q:a', '6', str(root/(name+'.ogg'))],
                   input=(.85*x/np.max(np.abs(x))).astype('<f4').tobytes(), check=True)


# A nail snags twice, then drags across a hollow plastic lid.
rub = np.convolve(noise, np.hanning(14), mode='same')
drag = rub*(.4+.6*np.cos(317*t+12*np.sin(34*t))**4)
save('trunk_scratch', drag*sum(np.exp(-((t-at)/width)**2)
      for at,width in [(.07,.02),(.19,.042),(.52,.14)]), .88)
crack = np.zeros_like(t)
for start, strength in [(.02,.4),(.057,1.),(.074,.58),(.138,.27)]:
    age = np.maximum(0,t-start)
    crack += strength*(noise*np.exp(-age*163)+np.sin(age*930)*np.exp(-age*34))*(age>0)
save('snap_wet', crack, .33)
