"""Export the assembled campus as glTF and each master separately for reuse.
blender -b HCM_UTE.blend --python-exit-code 1 -P Source/export.py
"""
import os,sys,bpy,json,csv,math
from pathlib import Path
base=Path(bpy.data.filepath).parent
scene=bpy.context.scene
masters={ob.name:ob for ob in scene.objects if ob.type=='MESH' and ob.asset_data}
meshobs=[o for o in scene.objects if o.type=='MESH']
assert len(masters)==len(set(o.data.name for o in meshobs))
for ob in meshobs:
    assert ob['master'] in masters and ob.data is masters[ob['master']].data
for k,ob in masters.items():
    assert ob.data.uv_layers.active
    assert all(math.isfinite(a) for pt in ob.bound_box for a in pt),k
    assert ob.data.polygons and ob.data.vertices and ob.data.materials
    assert not any(m is None for m in ob.data.materials)
for img in bpy.data.images:
    if img.source=='FILE' and img.name!='Render Result':assert img.packed_file,img.name
print('OK packed scene',len(masters),len(meshobs),flush=True)
out=base/'FBX';out.mkdir(exist_ok=True)
if 'FBX_ONLY' not in os.environ:
    bpy.ops.export_scene.gltf(filepath=str(base/'HCM_UTE.glb'),export_format='GLB',export_texcoords=True,export_normals=True,export_cameras=False,export_lights=False,export_materials='EXPORT',export_animations=False,export_yup=True,export_extras=True)
if 'GLB_ONLY' not in os.environ:
    # Relative texture paths; files live in the sibling Textures directory.
    for t in bpy.data.images:
        if t.packed_file:
            t.filepath='//Textures/'+Path(t.filepath).name
    bpy.ops.object.select_all(action='DESELECT')
    for i,(k,ob) in enumerate(masters.items()):
        ob.select_set(True);bpy.context.view_layer.objects.active=ob
        ob.location=(0,0,0);ob.rotation_euler=(0,0,0);ob.scale=(1,1,1)
        bpy.context.view_layer.update()
        f=out/(k+'.fbx')
        status=bpy.ops.export_scene.fbx(filepath=str(f),use_selection=True,object_types={'MESH'},global_scale=1,apply_unit_scale=True,apply_scale_options='FBX_SCALE_NONE',axis_forward='-Y',axis_up='Z',use_space_transform=True,bake_space_transform=True,mesh_smooth_type='FACE',use_triangles=True,path_mode='RELATIVE',embed_textures=False,bake_anim=False,add_leaf_bones=False)
        assert 'FINISHED' in status and f.stat().st_size>1024,k
        ob.select_set(False)
    print('Exported',len(masters),'FBX',flush=True)

