"""Validate the saved Blender project, including the external viewpoints."""
from pathlib import Path
import bpy,json
scene=bpy.context.scene
base=Path(bpy.data.filepath).parent
missing=[im.name for im in bpy.data.images if im.source=='FILE' and im.filepath and not im.packed_file and not Path(bpy.path.abspath(im.filepath)).exists()]
cameras=[o for o in scene.objects if o.type=='CAMERA']
refs=[o for o in bpy.data.collections if o.name.startswith('REF ')]
assert len(refs)==4 and all(c.hide_render for c in refs)
assert len(cameras)==10
assert not missing,missing
assert 'A1_ThapTrungTam' in scene.objects
assert 'B_W' in scene.objects and 'B_Cross' in scene.objects and 'B_E' in scene.objects
assert 'Gate_Main_01' in scene.objects and scene.objects['Gate_Main_01'].location.y < -125
assert min(o.location.x for o in scene.objects if o.type=='MESH')<-255
report=dict(objects=len(scene.objects),cameras=len(cameras),layers=[c.name for c in refs],
    camera_images=sum(len(c.data.background_images) for c in cameras),missing=missing,gate=list(scene.objects['Gate_Main_01'].location))
(base/'scene_check.json').write_text(json.dumps(report,indent=2,ensure_ascii=False),'utf8')
print(report)
