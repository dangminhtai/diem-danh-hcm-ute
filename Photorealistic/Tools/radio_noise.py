"""Recreate the public build's nonverbal 48 kHz radio interference. Requires ffmpeg."""
from pathlib import Path
import math, random, struct, subprocess
dest=Path(__file__).resolve().parents[1]/"Game/Season2/PA"
for key,length in dict(copy=3.50,light=2.50,new=2.91,phone=3.66,radio=1.66,window=2.94).items():
    r=random.Random(key)
    samples=bytearray()
    slow=fast=0.
    for i in range(round(length*48000)):
        t=i/48000
        noise=r.uniform(-1,1)
        slow+=.04*(noise-slow)
        fast+=.35*(noise-fast)
        gain=min(1,t*40,(length-t)*30)*(.12+.10*math.sin(t*6)**2+.35*(t<.04 or t>length-.08))
        samples.extend(struct.pack("<h",int(26000*gain*(fast-slow))))
    subprocess.run(["ffmpeg","-v","error","-y","-f","s16le","-ar","48000","-ac","1","-i","-","-c:a","libvorbis","-q:a","2",str(dest/(key+".ogg"))],input=samples,check=True)
