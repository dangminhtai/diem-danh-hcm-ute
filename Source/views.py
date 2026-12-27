import bpy,sys,os
from pathlib import Path
s=bpy.context.scene;root=Path(bpy.data.filepath).parent
a=sys.argv[sys.argv.index('--')+1:]
w,h,k=map(int,a[:3])
s.render.resolution_x=w;s.render.resolution_y=h;s.cycles.samples=k
s.render.resolution_percentage=100;s.render.use_persistent_data=True
s.cycles.use_denoising=False;s.cycles.use_adaptive_sampling=False
s.cycles.use_fast_gi=True;s.cycles.ao_bounces=1;s.world.light_settings.distance=3
s.cycles.max_bounces=2;s.cycles.diffuse_bounces=1
s.cycles.use_light_tree=False
s.world.cycles.sampling_method='NONE'
s.render.image_settings.file_format='PNG'
(root/'Views').mkdir(exist_ok=True)
bg=next(n for n in s.world.node_tree.nodes if n.type=='BACKGROUND')
slot=bg.inputs[0].links[0].from_node.inputs[2]
orig=slot.links[0].from_socket
for cam in a[3:]:
    if not slot.links:s.world.node_tree.links.new(orig,slot)
    s.camera=next(o for o in s.objects if o.type=='CAMERA' and o.name.startswith(cam+'_'))
    if cam in ['03','10']:
        bg=next(n for n in s.world.node_tree.nodes if n.type=='BACKGROUND')
        bg.inputs[0].links[0].from_node.inputs[2].default_value=(.89,.949,1,1)
        for link in list(bg.inputs[0].links[0].from_node.inputs[2].links):s.world.node_tree.links.remove(link)
    print('Render',cam,flush=True)
    s.render.filepath=str(root/'Views'/(s.camera.name+'.png'))
    bpy.ops.render.render(write_still=True)

