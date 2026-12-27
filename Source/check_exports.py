"""Read back the exported geometry in a clean, headless Blender session.
blender -b --factory-startup --python-exit-code 1 -P Source/check_exports.py
"""
from pathlib import Path
import os,sys,csv,bpy,json,struct,math
base=Path(os.environ.get('UTE_OUT',str(Path(__file__).resolve().parent.parent))).resolve()
assets={r['ID']:r for r in csv.DictReader((base/'Assets.csv').open(encoding='utf-8-sig'))}
entries=list(csv.DictReader((base/'Layout.csv').open(encoding='utf-8-sig')))
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def dims(key):return [float(assets[key][s]) for s in ['Width_m','Depth_m','Height_m']]
report={'blender':bpy.app.version_string,'expected_meshes':len(assets),'expected_nodes':len(entries)}
def glb():
    f=(base/'HCM_UTE.glb').open('rb')
    header,version,length,size,t=struct.unpack('<4sIIII',f.read(20))
    assert header==b'glTF' and version==2 and length==os.fstat(f.fileno()).st_size
    j=json.loads(f.read(size));f.close()
    assert len(j['meshes'])==len(assets)
    assert len([n for n in j['nodes'] if 'mesh' in n])==len(entries)
    assert all('bufferView' in t for t in j['images'])
    reset()
    res=bpy.ops.import_scene.gltf(filepath=str(base/'HCM_UTE.glb'))
    assert 'FINISHED' in res
    obs=[o for o in bpy.context.scene.objects if o.type=='MESH']
    missing=set(r['Object'] for r in entries)-set(o.name for o in obs)
    assert len(obs)==len(entries) and not missing,list(missing)[:5]
    err=0
    for r in entries:
        o=bpy.data.objects[r['Object']]
        err=max(err,max(abs(o.location[k]-float(r[co])) for k,co in enumerate(('X_m','Y_m','Z_m'))))
    report['glb']={'imported_mesh_nodes':len(obs),'embedded_textures':len(j['images']),'materials':len(j['materials']),'max_position_error_m':err}
    assert err<.002
    print('GLB_OK',report['glb'],flush=True)
def fbx():
    bad=[];checked=0;maxerr=0;missing_tex=set()
    reset()
    for name in assets:
        path=base/'FBX'/(name+'.fbx')
        result=bpy.ops.import_scene.fbx(filepath=str(path),use_image_search=False,use_anim=False)
        obs=[o for o in bpy.context.selected_objects if o.type=='MESH']
        if len(obs)!=1 or 'FINISHED' not in result:bad.append([name,'import']);continue
        ob=obs[0];bpy.context.view_layer.update()
        delta=max(abs(x-y) for x,y in zip(ob.dimensions,dims(name)))
        maxerr=max(maxerr,delta)
        if delta>.003 or ob.location.length>.001 or not ob.data.uv_layers or not ob.data.polygons:bad.append([name,'bounds / UV',delta,list(ob.dimensions)])
        for photo in bpy.data.images:
            if photo.source=='FILE' and not Path(bpy.path.abspath(photo.filepath)).exists():missing_tex.add(photo.name)
        checked+=1
        bpy.data.objects.remove(ob,do_unlink=True)
        if checked%20==0:print('FBX_CHECK',checked,'issues',bad[:2],flush=True)
    report['fbx']={'imported':checked,'issues':bad,'missing_images':sorted(missing_tex),'max_dimension_difference_from_csv_m':maxerr}
    print('FBX_DONE',report['fbx'],flush=True)
    assert checked==len(assets) and not bad and not missing_tex
if not os.environ.get('ONLY_FBX'):glb()
if not os.environ.get('ONLY_GLB'):fbx()
if 'glb' in report and 'fbx' in report:(base/'Validation.json').write_text(json.dumps(report,indent=2),encoding='utf-8')

