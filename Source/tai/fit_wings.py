"""Bundle points marked in the local L2ir0CDNb6o flyover. Units follow the A1 site plan.
Usage: .venv/Scripts/python Source/tai/fit_wings.py path/to/blender-anything/scripts
"""
import sys,json
from pathlib import Path
import numpy as np
from scipy.optimize import least_squares
sys.path.insert(0,sys.argv[1])
from solve_scene import solve,project,cam_R
out=Path(__file__).resolve().parents[2]/'Rebuilt/TaiRef'
surfaces={}
for name,y in [('north',19),('south',-19.8),('inner_n',5.1),('inner_s',-5.0),('a1front',-16.4),('a1back',16.4)]:
    surfaces[name]={'type':'vertical','from':[-62.3,y],'to':[62.3,y],'angle_sigma_deg':.5,'offset_sigma':1.2}
for name,x in [('east',62.3),('west',-62.3),('a1right',14),('a1left',-14)]:
    surfaces[name]={'type':'vertical','from':[x,-20],'to':[x,20],'angle_sigma_deg':.5,'offset_sigma':1}
for name,z in [('roof',19.6),('tower',44.88),('portico',7.7)]:
    surfaces[name]={'type':'level','z':z,'offset_sigma':2.5}
# Frame numbers refer to the two-second extraction starting at zero.
frames=[12,88,91,96,101,114]
points={}
def add(key,on,init,*marks):
    points[key]={'init':init,'on':on,'obs':{str(n):p for n,p in zip(frames,marks) if p}}
add('A3 NW','west+north+roof',[-62.3,19,19.6],[234,495],[194,186],[232,131],[290,151],[338,243],[501,376])
add('A5 NE','east+north+roof',[62.3,19,19.6],[1042,500],[1091,177],[1053,122],[1003,146],[958,244],[808,375])
add('A2 SW','west+south+roof',[-62.3,-19.8,19.6],[146,599],[120,381],[186,322],[261,327],[315,401],[496,460])
add('A4 SE','east+south+roof',[62.3,-19.8,19.6],[1134,605],[1164,372],[1104,313],[1031,323],[980,402],[813,460])
add('A3 SW','west+inner_n+roof',[-62.3,5.1,19.6],[203,526],[159,251],[209,197],[273,214],[325,300],[496,408])
add('A5 SE','east+inner_n+roof',[62.3,5.1,19.6],[1077,532],[1126,243],[1078,189],[1017,210],[971,301],[812,408])
add('A2 NW','west+inner_s+roof',[-62.3,-5,19.6],[181,549],[144,295],[198,240],[266,254],[319,336],[496,427])
add('A4 NE','east+inner_s+roof',[62.3,-5,19.6],[1101,556],[1143,286],[1092,230],[1026,249],[976,337],[813,428])
add('A1 SW','a1left+a1front+tower',[-14,-16.4,44.88],[511,361],[479,153],[501,140],[527,194],[549,300],[610,431])
add('A1 SE','a1right+a1front+tower',[14,-16.4,44.88],[773,362],[798,150],[782,136],[759,192],[744,301],[697,430])
add('A1 NW','a1left+a1back+tower',[-14,16.4,44.88],[535,310],None,None,[535,29],[554,153],[610,355])
add('A1 NE','a1right+a1back+tower',[14,16.4,44.88],[751,311],None,None,[753,28],[740,153],[696,355])
add('A1 entrance L','portico',[-8.8,-27.4,7.7],None,[576,505],[588,426],[597,415],[606,477],[634,490])
add('A1 entrance R','portico',[8.8,-27.4,7.7],None,[711,503],[705,424],[696,414],[688,477],[673,490])
add('A1 stair L','ground',[-7.6,-28.8,0],None,[594,558],[602,470],[608,447],[614,504],[636,504])
add('A1 stair R','ground',[7.6,-28.8,0],None,[694,558],[689,470],[684,446],[680,503],[673,504])
cfg=dict(image_size=[1280,720],extract_fps=.5,scale_hint=24,focal_guess=910,
         surfaces=surfaces,points=points,cameras={},relations=[
             dict(type='distance',points=['A3 NW','A5 NE'],value=124.6,sigma=1.7),
             dict(type='z',points=['A1 SW'],value=44.88,sigma=2.5)])
for n,pitch,d in zip(frames,[-21,-42,-49,-56,-60,-88],[128,128,131,158,180,377]):
    v=str(n)
    xyz=np.array([a['init'] for a in points.values() if v in a['obs']])
    uv=np.array([a['obs'][v] for a in points.values() if v in a['obs']])
    def cost(t):
        return (project(910,0,cfg['image_size'],t[:3],cam_R(np.radians(t[3:])),xyz)-uv).ravel()
    start=[0,-d*np.cos(np.radians(pitch)),20-d*np.sin(np.radians(pitch)),90,pitch,0]
    cfg['cameras'][v]=least_squares(cost,start,loss='soft_l1',f_scale=5).x.tolist()
(out/'scene.json').write_text(json.dumps(cfg,indent=1),'utf8')
s=solve(cfg)
(out/'solution.json').write_text(json.dumps(s,indent=1),'utf8')
for k,p in s['points'].items(): print(k,np.round(p,2))

