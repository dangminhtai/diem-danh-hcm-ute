"""Rebuild the three short, non-musical Liên thứ hai contact effects."""
from pathlib import Path
import numpy as np
import soundfile as sf

RATE = 44100
DIR = Path(__file__).resolve().parents[1] / 'Game' / 'Audio'
rng = np.random.default_rng(401104)


def effect(name, data):
    data[-480:] *= np.linspace(1, 0, 480)
    sf.write(DIR / (name + '.ogg'), .78 * data / np.max(np.abs(data)), RATE, subtype='VORBIS')


def tap(name, modes):
    # Only one impact. The game schedules the individual taps from player input.
    t = np.arange(int(RATE * .32)) / RATE
    y = rng.normal(0, .24, len(t)) * np.exp(-t * 830)
    for f, amp, damping in modes:
        y += amp * np.sin(t * np.pi * 2 * f) * np.exp(-damping * t)
    effect(name, y * (1 - np.exp(-t * 4900)))


tap('carbon_tap', [(179, .44, 46), (363, .51, 51), (786, .35, 84),
                   (1649, .31, 137), (2951, .22, 192), (4482, .16, 379)])
tap('carbon_glass', [(139, .55, 33), (246, .5, 47), (941, .25, 29),
                     (2377, .17, 45), (4124, .08, 82)])
t = np.arange(int(RATE * .74)) / RATE
paper = rng.normal(0, .28, len(t))
paper = np.convolve(paper, [1., .85, .56, .22, -.23, -.59, -.84, -.74, -.23], 'same')
force = np.zeros_like(t)
for start, duration, level in [(.0, .174, .74), (.184, .118, .48), (.34, .22, .93), (.59, .121, .58)]:
    u = np.clip((t - start) / duration, 0, 1)
    force += level * np.sin(np.pi * u) ** .68
fiber = np.interp(t, t[::189], rng.uniform(.11, .93, len(t[::189])))
effect('carbon_rub', paper * force * fiber)
