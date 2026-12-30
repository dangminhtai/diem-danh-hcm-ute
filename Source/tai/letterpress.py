"""Cut printable outlines for the D1-104 display face. Source Oswald, SIL OFL 1.1.
Run from the repository with fonttools, Pillow, NumPy and OpenCV installed.
"""
from pathlib import Path
import random
import cv2
import numpy as np
from PIL import ImageFont
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

dest = Path(__file__).resolve().parents[2] / 'Photorealistic/Game/Typography'
source = dest / 'Oswald[wght].ttf'
face = ImageFont.truetype(str(source), 180)
face.set_variation_by_axes([628])
base = TTFont(source)
chars = sorted(k for k in base.getBestCmap() if k<0x250 or 0x1e00<=k<=0x1eff or 0x2000<=k<=0x2030)
cmap = {k:'uni%04X'%k for k in chars if k>=32}
glyphs = {'.notdef':TTGlyphPen(None).glyph()}
metrics = {'.notdef':(500,0)}
for code,name in cmap.items():
    c=chr(code)
    rng=random.Random(code+401)
    mask,offset=face.getmask2(c,mode='L',anchor='ls')
    pen=TTGlyphPen(None)
    w,h=mask.size
    left=offset[0]*10
    if w and h:
        a=np.asarray(mask,dtype=np.uint8).reshape(h,w)
        a=np.pad(a,5)
        # Irregular fragments of ink pull away along the grain of the paper.
        for i in range(int(w*h/142)):
            x,y=rng.randint(2,w+8),rng.randint(2,h+8)
            if a[y,x]>70:
                cv2.ellipse(a,(x,y),(rng.choice([1,1,1,2]),rng.randint(1,3)),rng.randrange(180),0,360,0,-1)
        for i in range(6):
            x,y=rng.randint(-7,w+5),rng.randint(3,h+7)
            cv2.line(a,(x,y),(x+rng.randint(6,32),y-rng.randint(0,5)),0,rng.choice([1,1,2]))
        if c.isalpha():
            x,y=rng.randint(4,w+4),rng.randint(8,max(h,8))
            cv2.line(a,(x,y),(x-3,y+27),0,1)
        contours,_=cv2.findContours((a>109).astype(np.uint8),cv2.RETR_LIST,cv2.CHAIN_APPROX_SIMPLE)
        slope=rng.uniform(-.024,.024)
        shift=rng.randint(-21,21)
        pts=[]
        for cnt in contours:
            if abs(cv2.contourArea(cnt))<1.9:continue
            path=[]
            for x,y in cv2.approxPolyDP(cnt,.69,True).reshape(-1,2)[::-1]:
                u,v=int(x)-5+offset[0],5-int(y)-offset[1]
                path.append((round((u+slope*v)*10+rng.uniform(-6,6)),round(v*10+shift+rng.uniform(-6,6))))
            if len(path)<3:continue
            pen.moveTo(path[0])
            for p in path[1:]:pen.lineTo(p)
            pen.closePath()
            pts.extend(path)
        if pts:left=min(p[0] for p in pts)
    glyphs[name]=pen.glyph()
    metrics[name]=(round(face.getlength(c)*10),left)
font=FontBuilder(1800,isTTF=True)
font.setupGlyphOrder(list(glyphs))
font.setupCharacterMap(cmap)
font.setupGlyf(glyphs)
font.setupHorizontalMetrics(metrics)
font.setupHorizontalHeader(ascent=2100,descent=-540)
font.setupNameTable(dict(familyName='Vang Mat 401',styleName='Regular',uniqueFontIdentifier='Vang Mat 401 1.0',fullName='Vang Mat 401',psName='VangMat401',version='Version 1.0',copyright=base['name'].getDebugName(0)+' · Modified for Diem Danh',licenseDescription='SIL Open Font License 1.1. See oswald-OFL.txt.',licenseInfoURL='https://openfontlicense.org/'))
font.setupOS2(sTypoAscender=2100,sTypoDescender=-540,usWinAscent=2220,usWinDescent=580)
font.setupPost()
font.setupMaxp()
font.save(dest/'VangMat401.ttf')
print(len(cmap),'glyphs')
