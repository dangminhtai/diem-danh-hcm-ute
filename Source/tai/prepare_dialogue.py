"""Stage approved, tightly edited mono/stereo WAV takes without touching the game.

python Source/tai/prepare_dialogue.py Rebuilt/VoiceLab/dry Rebuilt/VoiceLab/mix
Files are named after keys in Case.LINES. A single retake is sufficient.
"""
import argparse
import json
from pathlib import Path

import numpy as np
import soundfile as sf
from scipy.signal import butter, resample_poly, sosfilt

GAME = Path(__file__).resolve().parents[2] / "Photorealistic/Game"
RATE = 48000
# Active-speech RMS, before distance, in-game volume and the master limiter.
LEVEL = {
    "wake": -22, "sorry": -22, "alarm": -18, "exam": -18, "class": -17,
    "far": -18, "near": -21, "ink": -22, "plea": -20, "answer": -21,
    "guard": -16, "blocked": -18, "room": -18, "broken": -21,
    "hold_door": -17, "inside": -21, "again": -22, "rest": -21,
    "reply": -21, "gasp": -22, "winded": -22, "run": -15, "window": -20,
}


def prepare(path):
    data, rate = sf.read(path, always_2d=True)
    x = resample_poly(data.mean(axis=1), RATE, rate)
    if len(x) < RATE // 4 or not np.isfinite(x).all() or np.max(abs(x)) < .001:
        raise ValueError(f"Empty, invalid or too short: {path}")
    x = sosfilt(butter(2, 68, fs=RATE, btype="highpass", output="sos"), x)
    # Do not compress breaths or gaps to the level of the words.
    width = RATE // 40
    power = np.mean(x[:len(x)//width*width].reshape(-1, width)**2, axis=1)
    active = np.mean(power[power > power.max() * .01]) ** .5
    gain = 10 ** (LEVEL.get(path.stem, -19.5) / 20) / active
    x *= min(gain, .82 / np.max(abs(x)))
    ramp = np.linspace(0, 1, RATE // 200)
    x[:len(ramp)] *= ramp
    x[-len(ramp):] *= ramp[::-1]
    return x


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("takes", type=Path)
    parser.add_argument("stage", type=Path)
    args = parser.parse_args()
    if args.stage.resolve().is_relative_to(GAME.resolve()):
        parser.error("Choose a staging folder outside the game and audition the files first.")
    script = (GAME / "Scripts/case.gd").read_text(encoding="utf8")
    lines, _ = json.JSONDecoder().raw_decode(script.split("const LINES = ", 1)[1])
    files = sorted(p for p in args.takes.glob("*.wav") if p.stem in lines)
    if not files:
        parser.error("No WAV files named after dialogue IDs.")
    args.stage.mkdir(parents=True, exist_ok=True)
    for path in files:
        x = prepare(path)
        out = args.stage / (path.stem + ".ogg")
        sf.write(out, x, RATE, format="OGG", subtype="VORBIS", compression_level=.68)
        print(f"{path.stem:12} {len(x)/RATE:5.2f}s  {lines[path.stem]}")


if __name__ == "__main__":
    main()
