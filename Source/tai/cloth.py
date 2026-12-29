"""Bake the hanging poncho and blanket with Blender's cloth physics. No photo textures."""
from pathlib import Path
import bpy, sys
import numpy as np
base=Path(__file__).resolve().parents[2]
sys.path.insert(0,sys.argv[sys.argv.index('--')+1])
import kit
kit.reset()
out=base/'Rebuilt/TaiRef'
def cache(obj,filename):
    bpy.context.view_layer.update()
    me=obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    me.calc_loop_triangles()
    pos=np.array([(v.co.x,v.co.z,-v.co.y) for v in me.vertices],np.float32)
    nor=np.array([(v.normal.x,v.normal.z,-v.normal.y) for v in me.vertices],np.float32)
    uv=np.zeros((len(pos),2),np.float32)
    if me.uv_layers:
        for l in me.loops:uv[l.vertex_index]=me.uv_layers.active.data[l.index].uv[:]
    ix=np.array([f.vertices[:] for f in me.loop_triangles],np.int32).reshape(-1)
    assert np.isfinite(pos).all() and len(ix)>0
    np.savez_compressed(out/(filename+'.npz'),p=pos,n=nor,uv=uv,ix=ix)
    print(filename, len(ix)//3, pos.min(0),pos.max(0),flush=True)
ochre=kit.mat('Poncho ochre',kit.srgb(203,137,46),rough=.33)
coat,=kit.hang([dict(name='Poncho',mat=ochre,normal=(0,1,0),size=(1.17,1.24),res=.032,
  pins=[((.28,.84),(-.19,0,1.77)),((.5,1),(0,0,1.935)),((.72,.84),(.19,0,1.77))],
  outline=[(.035,.03),(.965,.03),(.9,.48),(1,.54),(.79,.819),(.625,.88),(.57,.99),(.43,.99),(.375,.88),(.21,.819),(0,.54),(.1,.48)],bend=.36,thick=.003)],steps=73)
cache(coat,'coat')
kit.reset()
cloth=kit.mat('cotton',kit.srgb(90,113,127),rough=.86)
bed=kit.box('bed',(0,0,-.06),(1.1,2.08,.12),cloth)
cover,=kit.drape([dict(name='Bedspread',mat=cloth,at=(0,-.1),z=.18,size=(1.28,1.66),res=.039,squeeze=.89)],solids=[bed],lumps=[(-.1,.15,.01,.311,.272,.094,0),(.12,-.31,.032,.363,.25,.082,.47)],steps=51)
cache(cover,'bed')

