"""Align selected landmarks in Fig. 1 for an overlay, NOT a survey.
Pixels recorded at the 1160 px wide inspection copy. Fit and check sets are disjoint.
"""
import numpy as np
from pathlib import Path
import json
here=Path(__file__).resolve().parent
gis=json.loads((here/'footprints.json').read_text('utf8'))
game=here.parents[1]/'Photorealistic/Game/Models'
actual=json.loads((game/'Grounds.json').read_text('utf8'))
def center(wid):
    q=np.array(gis['ways'][str(wid)]['points'])
    return .5*(q.min(0)+q.max(0))
# Correspondences from paper, OSM. Some symbolic polygons merge several structures.
fit=[('A1',624,777,242465209),('C',565,251,239828235),('D',549,468,239828238),
     ('E1',304,694,239935697),('Căn tin',410,705,239935805),('Việt Đức',834,644,239828239),
     ('Sân bóng',835,888,239934210),('Xưởng in',178,707,239936156),('B',666,266,239828234),
     ('Nhà xưởng',850,511,239828241)]
xy=np.array([[x,y,1] for _,x,y,_ in fit])
targets=np.array([center(k) for *_,k in fit])
affine=np.linalg.lstsq(xy,targets,rcond=None)[0]
errors=xy@affine-targets
poly=np.array(gis['ways']['218273808']['points'])
area=abs(np.sum(poly[:-1,0]*poly[1:,1]-poly[:-1,1]*poly[1:,0])*.5)
ref=[('A',550,1043),('E',199,1065),('B',851,128),('KỸ XƯỞNG',894,215),('F',1090,760)]
gates={'A':[-22.088,126.858],**actual['gates']}
checks=[]
for gate,x,y in ref:
    pred=np.array([x,y,1])@affine
    checks.append(dict(gate=gate,px=[x,y],figure=pred.round(2).tolist(),road=gates[gate],difference_m=round(float(np.linalg.norm(pred-gates[gate])),2)))
out=dict(credit=gis['attribution'],drawing='Tạp chí Xây dựng • Hình 1 • 2025 • inspection width 1160 px',fit=fit,
         affine=affine.tolist(),rms_m=round(float(np.sqrt(np.mean(np.sum(errors**2,axis=1)))),2),checks=checks,
         osm_area_m2=round(float(area)),note='Differences between two sources, not measured site errors. A uses the eastern lane.')
(here/'alignment.json').write_text(json.dumps(out,ensure_ascii=False,indent=2),'utf8')
print(out['rms_m'],out['osm_area_m2'],[(t['gate'],t['difference_m']) for t in checks])
