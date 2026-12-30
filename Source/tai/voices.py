"""Prepare offline rehearsal takes with installed VieNeu-TTS 3.9.2.
Usage: python voices.py <scratch-folder> [line ...]. Named lines are retakes.
The shipped oggs include individually directed performances. This optional helper
creates new guide takes, not a reproduction of the final performance.
"""
import json
import random
import sys
from pathlib import Path
import numpy as np
from vieneu import Vieneu

root = Path(__file__).resolve().parents[2]
output = Path(sys.argv[1])
output.mkdir(exist_ok=True, parents=True)
script = (root/"Photorealistic/Game/Scripts/case.gd").read_text("utf8")
lines, _ = json.JSONDecoder().raw_decode(script.split("const LINES = ",1)[1])
female, _ = json.JSONDecoder().raw_decode(script.split("const FEMALE = ",1)[1])
cast = dict.fromkeys(female, "Kim Thanh")
cast["teacher"] = "Thùy Dung"
engine = Vieneu(device="cpu", threads=5)
for i, (key, line) in enumerate(lines.items()):
    out = output/(key+".wav")
    if sys.argv[2:] and key not in sys.argv[2:]:
        continue
    if not sys.argv[2:] and out.exists():
        continue
    seed = i+4100
    random.seed(seed)
    np.random.seed(seed)
    voice = cast.get(key, "Thái Sơn")
    text = line.replace("…", "...")
    # The short lead-in is cut during mixing. Keeps onsets of e.g. "Hai" intact.
    if key in {"wake", "class", "room", "exam", "exit", "still", "power", "clock",
               "broken", "again", "locked", "ask", "run"}:
        text = ("Khoan đã... " if key in {"locked","run"} else "Ừm... ") + text
    audio = engine.infer(text=text, voice=voice, temperature=.76)
    engine.save(audio, str(out))
    print(key, voice, "%.2f s" % (len(audio)/engine.sample_rate), flush=True)
