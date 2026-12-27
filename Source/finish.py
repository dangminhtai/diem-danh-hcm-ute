# Run after building all assets in build.py
sun=K.daylight(41,-47,4.35,(.66,.806,1),.885,3.1)
K.evidence(sun,'guessed','Nắng minh họa, không hiệu chỉnh theo thời điểm chụp.')
N=s.world.node_tree.nodes;L=s.world.node_tree.links
bg=next(n for n in N if n.type=='BACKGROUND')
tc=N.new('ShaderNodeTexCoord');sep=N.new('ShaderNodeSeparateXYZ')
L.new(tc.outputs['Normal'],sep.inputs[0])
math1=N.new('ShaderNodeMath');math1.operation='ABSOLUTE';L.new(sep.outputs['Z'],math1.inputs[0])
sky=N.new('ShaderNodeValToRGB')
sky.color_ramp.elements[0].color=(1.27,1.56,1.74,1);sky.color_ramp.elements[1].color=(.077,.245,.61,1)
sky.color_ramp.elements.new(.46).color=(.235,.59,1.1,1)
L.new(math1.outputs[0],sky.inputs[0])
noise=N.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=5;noise.inputs['Detail'].default_value=7
L.new(tc.outputs['Normal'],noise.inputs[0])
cloud=N.new('ShaderNodeValToRGB');cloud.color_ramp.elements[0].position=.53;cloud.color_ramp.elements[1].position=.68;L.new(noise.outputs[0],cloud.inputs[0])
mix=N.new('ShaderNodeMixRGB');L.new(cloud.outputs[0],mix.inputs[0]);L.new(sky.outputs[0],mix.inputs[1]);mix.inputs[2].default_value=(2.25,2.4,2.56,1)
ray=N.new('ShaderNodeLightPath')
switch=N.new('ShaderNodeMixRGB');switch.inputs[1].default_value=(.67,.804,1,1)
L.new(ray.outputs[0],switch.inputs[0]);L.new(mix.outputs[0],switch.inputs[2]);L.new(switch.outputs[0],bg.inputs[0])
group('99  |  Camera')
cams=[]
def camera(name,eye,target,lens=32,ortho=0):
    d=bpy.data.cameras.new(name)
    o=K.link(bpy.data.objects.new(name,d));d.lens=lens;d.clip_end=2500;d.clip_start=.08
    if ortho:d.type='ORTHO';d.ortho_scale=ortho
    o.location=eye;o.rotation_euler=(V(target)-V(eye)).to_track_quat('-Z','Y').to_euler()
    cams.append(o)
camera('01_CongChinh',(-28.85,-128,1.8),(-28,-111,4.22),28)
camera('02_TrungTam',(0,-82,2.18),(0,-14,21.87),24)
camera('03_ToanCanh',(-197,-400,363),(-13,71,2),32,687)
camera('04_QuangTruong',(58,-131,75),(0,-6,12),36)
camera('05_KhuF',(87,1,18),(103,76,14),35)
camera('06_KhuE',(-300,-177,124),(-180,6,3),35)
camera('07_GiangDuong',(-11.7,135,1.99),(-16,123.5,1.92),19)
camera('08_PhoSinhVien',(-11,-135,1.84),(-33,-149,3.76),28)
camera('09_ThuVien',(0,113,9),(0,167,5),28)
camera('10_BanDo',(0,0,640),(0,0,0),35,618)
cams[-1].location=(-35,112,640)
s.camera=cams[3]
if os.environ.get('TEST'):
    t=K.box('TestGround',(0,0,-.23),(400,400,.46),M['road'],bevel=0)
    for cam in cams[:2]:
        s.camera=cam
        s.render.resolution_x=900;s.render.resolution_y=560;s.cycles.samples=3
        s.render.filepath=str(root/(cam.name+'.png'));bpy.ops.render.render(write_still=True)
else:
    s.cycles.use_fast_gi=True
    s.world.light_settings.distance=3
    s.cycles.ao_bounces=1
    s.cycles.samples=48
    s.cycles.use_light_tree=False
    s.world.cycles.sampling_method='NONE'
    for a in bpy.context.screen.areas:
        if a.type=='VIEW_3D':
            v=a.spaces.active;v.clip_end=2400;v.clip_start=.1
            v.overlay.show_overlays=False;v.shading.color_type='MATERIAL'
            v.shading.show_cavity=True;v.shading.cavity_type='WORLD';v.shading.show_shadows=True
            v.region_3d.view_distance=149;v.region_3d.view_location=(0,-7,12)
            v.region_3d.view_rotation=s.camera.rotation_euler.to_quaternion()
            v.region_3d.view_perspective='CAMERA';v.region_3d.view_camera_zoom=8
    bpy.context.preferences.filepaths.save_version=0
    bpy.context.view_layer.update()
    with open(root/'Layout.csv','w',encoding='utf-8-sig',newline='') as fp:
        csv.writer(fp).writerows([['ID','Object','Collection','X_m','Y_m','Z_m','Yaw_deg','ScaleX','ScaleY','ScaleZ']]+records)
    K.write_evidence(str(root/'Evidence.md'))
    with open(root/'Assets.csv','w',encoding='utf-8-sig',newline='') as fp:
        wr=csv.writer(fp)
        wr.writerow(['ID','Collection','Instances','Width_m','Depth_m','Height_m','Triangles','Materials','Basis','Description'])
        for k,me in data.items():
            o=templates[k];me.calc_loop_triangles()
            wr.writerow([k,o.users_collection[0].name,counter[k],*[round(max(v.co[i] for v in me.vertices)-min(v.co[i] for v in me.vertices),3) for i in range(3)],len(me.loop_triangles),len(me.materials),*meta[k]])
    print('Summary',len(data),len(records),flush=True)
    K.save(str(root/'HCM_UTE.blend'))

