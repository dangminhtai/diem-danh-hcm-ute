"""Create a reproducible local metric frame from the public campus features.
Run outside Blender. Read only the campus ways listed here, no user metadata.
Derived database © OpenStreetMap contributors, ODbL 1.0.
"""
from pathlib import Path
import math, json, xml.etree.ElementTree as ET
from urllib.request import urlopen
here=Path(__file__).resolve().parent
src=here.parents[1]/'Rebuilt/refs/osm.xml'
url='https://api.openstreetmap.org/api/0.6/map?bbox=106.766,10.848,106.776,10.856'
if not src.exists():
    src.parent.mkdir(exist_ok=True,parents=True)
    with urlopen(url,timeout=45) as f:src.write_bytes(f.read())
data=ET.parse(src)
nodes={v.get('id'):(float(v.get('lon')),float(v.get('lat'))) for v in data.findall('node')}
ways={int(w.get('id')):w for w in data.findall('way')}
def coords(wid):
    return [nodes[v.get('ref')] for v in ways[wid].findall('nd')]
# WGS84 first-order tangent plane, axis chosen along the wings of A1.
p=coords(242465209)[:-1]
lon,lat=[sum(v)/len(v) for v in zip(*p)]
rad=math.pi/180
d=1-.00669437999014*math.sin(lat*rad)**2
east=6378137*rad*math.cos(lat*rad)/math.sqrt(d)
north=6378137*rad*(1-.00669437999014)/(d**1.5)
a=6*rad
def project(x,y):
    u,v=(x-lon)*east,(y-lat)*north
    return [round(u*math.cos(a)-v*math.sin(a),3), round(-u*math.sin(a)-v*math.cos(a),3)]
groups={
 'boundary':[218273808],
 'roads':[32577427,32580070,32587060,32587062,224492699,256497912,256497913,293328210,293328211,607291204,607291206,608254559,608254560,608254564,608254565,695757489,695757490,849427488,1042100352],
 'footprints':[242465209,527116693,527116694,527116695,527116696,239828233,239828234,239828235,239828236,239828237,239828238,239828239,239828240,239828241,239828242,239934210,239934211,239935697,239935805,239935806,239936156,239936157,239936158,239936581,239936582,239936583,239936713,239936714,239936715,239936716,292832529,294914211,294914212,294914213,305448091,305448092,305448093,305448094,527116697,527116698,590275790,590275791]
}
out=dict(attribution='© OpenStreetMap contributors | https://www.openstreetmap.org/copyright | ODbL 1.0',url=url,
         epoch=data.find('meta').get('osm_base') if data.find('meta') is not None else None,
         origin=[lon,lat],east=east,north=north,angle=6,axes='x, z (Blender X, -Y)',groups=groups,ways={})
for ids in groups.values():
    for wid in ids:
        w=ways[wid];tags={t.get('k'):t.get('v') for t in w.findall('tag')}
        out['ways'][wid]=dict(version=w.get('version'),name=tags.get('name'),points=[project(*v) for v in coords(wid)])
(here/'footprints.json').write_text(json.dumps(out,ensure_ascii=False,indent=1),'utf8')
for k,w in out['ways'].items():
    if k not in groups['footprints']:continue
    pts=w['points'][:-1]
    x,z=list(zip(*pts))
    print(k,w['name'] or '-',*(round(v,1) for v in [(min(x)+max(x))/2,(min(z)+max(z))/2,max(x)-min(x),max(z)-min(z)]))
print('boundary',out['ways'][218273808]['points'])
