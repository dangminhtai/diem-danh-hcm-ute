"""Create short, non-musical mechanical sounds for A5. Requires numpy, scipy and FFmpeg."""
from pathlib import Path
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt

AUDIO = Path(__file__).resolve().parents[2] / "Photorealistic/Game/Audio"
SR = 48000
rng = np.random.default_rng(214)


def time(duration):
    return np.arange(round(duration*SR))/SR


def grain(t, lo, hi):
    return sosfilt(butter(3, [lo, hi], fs=SR, btype="bandpass", output="sos"), rng.standard_normal(len(t)))


def ogg(name, signal, peak=.75):
    samples = np.asarray(signal * (peak / max(.001, np.max(np.abs(signal)))), dtype="<f4")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1",
                    "-i", "-", "-c:a", "libvorbis", "-q:a", "6", str(AUDIO / (name+".ogg"))],
                   input=samples.tobytes(), check=True)


def impact(t, start, modes, decay, grit=1.):
    u = np.maximum(0., t-start)
    wave = sum(amp * np.sin(u*2*np.pi*freq) for freq, amp in modes)
    wave += grit*grain(t, 900, 7800)*np.exp(-u/.012)
    return wave * (1-np.exp(-u/.0005)) * np.exp(-u/decay)


def foley():
    # A quartz wheel dips twice, catching on the same tooth.
    t = time(.31)
    ogg("clock_tick", impact(t, .006, [(890,.28),(3960,.32)], .009)
        + .36*impact(t,.051, [(660,.38),(2240,.38)], .014), .63)
    t = time(.53)
    ogg("heel", impact(t, .005, [(171,1.),(688,.65),(1920,.54)], .031, 1.9)
        + impact(t,.079,[(94,.35),(324,.29)],.055,.4))
    t = time(1.23)
    x = np.zeros_like(t)
    for i,start in enumerate([.005,.276,.439,.534,.592,.633,.677,.716]):
        x += .66**i * impact(t, start, [(527,.33),(1381,.43),(3420,.65)], .028, 1.)
    x += grain(t, 490, 2400)*.085*np.clip((t-.7)*11,0,1)*np.clip((1.17-t)*4,0,1)*(.5+.5*np.sin(t*73))
    # Preserve the recorded desk impact. The synthesized one is a fallback.
    if not (AUDIO / "pen_drop.ogg").exists():
        ogg("pen_drop", x)
    t = time(1.53)
    x = np.zeros_like(t)
    for a,b in [(.05,.49),(.78,1.26)]:
        envelope = np.interp(t,[a,a+.055,b-.044,b,b+.08],[0,.94,1,.37,0])
        phase = np.cumsum(2*np.pi*(128+37*envelope+2*np.sin(t*53))/SR)
        x += envelope*(.7*np.sin(phase)+.37*np.sin(2*phase)+.17*np.sin(4*phase)+.26*grain(t,300,2300))
        x += impact(t,a+.03,[(218,.11),(428,.13)],.042,.36)
    ogg("vibration", x)
    t = time(1.36)
    x = np.zeros_like(t)
    for a,b in [(.012,.19),(.352,.536),(.701,1.01)]:
        x += np.sin(t*2*np.pi*843)*np.interp(t,[a,a+.011,b,b+.024],[0,1,1,0])
    ogg("overload",x,.55)
    t = time(1.75)
    x = np.sin(np.cumsum((58.-23.*t)*2*np.pi/SR)) + 2.61*grain(t,31,110)
    x *= np.exp(-t/.44)*(1-np.exp(-t/.009))*np.clip((1.75-t)*8.,0.,1.)
    x += impact(t,.027,[(86,.36),(147,.21)],.23,.25)
    ogg("underfloor", x)


if __name__ == "__main__":
    foley()
