"""Assemble the editable Field base with the new story geometry in Blender 5.
blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P Source/tai/build.py -- <skill>/scripts/blender
"""
import bpy, sys, math, json
from pathlib import Path
from mathutils import Vector, Matrix
sys.path[:0]=[str(Path(__file__).resolve().parent),sys.argv[sys.argv.index('--')+1]]
import geometry, kit
root=geometry.ROOT
out=root/'Rebuilt'
game=root/'Photorealistic/Game'
ref=out/'TaiRef'
g=geometry.build()
bpy.ops.wm.open_mainfile(filepath=str(out/'HCM-UTE_Field.blend'),load_ui=False,use_scripts=False)
scene=bpy.context.scene
scene.name='Điểm Danh • D1-104 và A5-401'
scene['limits']='Tuyến đang phát triển. A5 dựng theo video và tour 015, D1 theo tour 088. Nội thất từng phòng và mối đe dọa hư cấu.'
scene['comparison']='Original HCM_UTE.blend snapshot • Rebuilt/TaiRef/original.json. Base HCM-UTE_Field, no survey measurements.'
scene['video_frames']='L2ir0CDNb6o: f12 f88 f91 f96 f101 f114 • Pa_6CIIm5zE: 16,32,50s • PXlK5z4uuo8: 42,150,300s • 8W1IxRjnXXg: 42,78s'
solution=json.load(open(ref/'solution.json'))
scene['median_px']=solution['median_px']
scene['p90_px']=solution['p90_px']
for ob in list(bpy.data.objects):
    if ob.name in g.meta['replace'] or (ob.type=='FONT' and (ob.data.body in ['A5','A4','KÝ TÚC XÁ D','A5     /     A4'] or (ob.data.body=='KHU B' and abs(ob.location.x-5.2)<.05))):
        bpy.data.objects.remove(ob,do_unlink=True)
    elif ob.type in ('MESH','CURVE','LIGHT'):
        kit.evidence(ob,'estimated' if ob.type=='MESH' and 'reference' in ob else 'guessed',ob.get('reference','Inherited scene • interpreted base or guide'))
def col(name):
    c=bpy.data.collections.new(name)
    scene.collection.children.link(c)
    return c
ac=col('10  |  A4 • A5 • 401 • cầu thang')
dc=col('11  |  KTX D • D1-104')
bc=col('12  |  Khu B • Khoa Hóa học và Khoa học Sự sống')
cc=col('13  |  Máy quay • khớp khung hình')
props=col('14  |  Đạo cụ và biển • D1-104')
lights=col('15  |  Đèn • D1-104')
def link(ob,target):
    for c in list(ob.users_collection):c.objects.unlink(ob)
    target.objects.link(ob)
pre=set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=str(game/'Models/NightCampus.glb'),merge_vertices=False)
for ob in list(bpy.data.objects):
    if ob in pre or ob.type!='MESH':continue
    key=ob.name.split('.')[0]
    status,basis=g.meta['evidence'][key]
    kit.evidence(ob,status,basis)
    ob['runtime_key']=key
    link(ob,dc if key.startswith('D1_') else bc if key in ['B_connector','Footway'] else props if key.startswith('Pickup') else ac)
    centre=sum((Vector(pt) for pt in ob.bound_box),Vector())/8.
    ob.data.transform(Matrix.Translation(-centre));ob.matrix_world=ob.matrix_world@Matrix.Translation(centre)
    if key=='Shutter':ob.hide_render=True;ob.hide_set(True)
    for m in ob.data.materials:
        if not m:continue
        ident=m.name.split('.')[0]
        if ident in ['rainpane','glass'] and ident=='rainpane':
            m.surface_render_method='BLENDED'
            m.node_tree.nodes.get('Principled BSDF').inputs['Alpha'].default_value=.23
        tile=bpy.data.materials.get(ident)
        if tile and tile!=m and ident in ['brick','tile','metal','table','wall','enamel','M_floor','wood','stucco','iron','M_pave']:
            ob.data.materials[list(ob.data.materials).index(m)]=tile
after=col('16  |  A5-401 • Đồng hồ và dấu vết')
pre=set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=str(game/'Models/AfterHours.glb'),merge_vertices=False)
for ob in list(bpy.data.objects):
    if ob in pre or ob.type!='MESH':continue
    link(ob,after)
    if ob.name in ('Examinee','Fingers'):
        ob.hide_render=True
        ob.hide_set(True)
pre=set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=str(game/'Models/D104Phone.glb'),merge_vertices=False)
for ob in list(bpy.data.objects):
    if ob in pre or ob.type!='MESH':continue
    link(ob,props)
    ob.matrix_world = (Matrix.Translation((18.669,307.654,.851)) @
                       Matrix.Rotation(1.45,4,'Z') @ Matrix.Rotation(-math.pi/2,4,'X') @ ob.matrix_world)
font=bpy.data.fonts.load(str(game/'Typography/BeVietnamPro-Bold.ttf'),check_existing=True)
def paint(k):
    name='D104 '+k
    if bpy.data.materials.get(name):return bpy.data.materials[name]
    c=geometry.g.palette.get(k,[.84,.87,.78,1])
    m=bpy.data.materials.new(name);m.diffuse_color=c
    return m
for txt,x,y,z,sz,color,yaw,ax,_,_ in g.meta['sign']:
    fontdata=bpy.data.curves.new(txt,'FONT')
    fontdata.body=txt;fontdata.font=font;fontdata.size=sz*1.28
    fontdata.align_x='CENTER';fontdata.align_y='CENTER';fontdata.materials.append(paint(color))
    ob=bpy.data.objects.new(txt,fontdata);props.objects.link(ob)
    ob.location=(x,-z,y);ob.rotation_euler=(math.pi/2+ax,0,yaw)
for x,y,z,color,power,span,mode,*_ in g.meta['light']:
    lamp=bpy.data.lights.new(mode,'POINT')
    lamp.color={'amber':(1,.4,.17),'warm':(1,.5,.24),'moon':(.36,.62,1),'red':(1,.06,.021)}.get(color,(.57,.97,.87))
    lamp.energy=power*31;lamp.shadow_soft_size=.23
    ob=bpy.data.objects.new(mode,lamp);lights.objects.link(ob);ob.location=(x,-z,y)
    kit.evidence(ob,'guessed','Night lighting for the story')
def camera(name,p,to,deg=86):
    cam=bpy.data.cameras.new(name);cam.clip_start=.03;cam.clip_end=1500;cam.angle=math.radians(deg)
    ob=bpy.data.objects.new(name,cam);cc.objects.link(ob)
    ob.location=p;ob.rotation_euler=(Vector(to)-ob.location).to_track_quat('-Z','Y').to_euler()
    return ob
hero=camera('D104 • A4 – A5',(22.9,1.2,1.69),(54,1.31,5.41),97)
camera('D104 • D1-104',(21.26,303.87,1.72),(20.19,306.94,1.23),98)
camera('D104 • Sân B',(9.83,264.74,1.56),(17.7,258.9,3.47))
camera('D104 • Đồng hồ',(25.05,13.431,16.077),(23.66,13.431,16.077),70)
camera('D104 • A5-401',(34.93,9.566,14.394),(26.742,14.04,14.258),96)
camera('D104 • Hành lang',(22.565,6.617,14.398),(40.533,6.2,14.21))
camera('D104 • Cửa sổ',(50.334,16.674,14.283),(50.321,24.,12.772))
for key,view in solution['cameras'].items():
    ob=camera('L2 • '+str(int(key)*2)+' s',view['pos'],(0,0,0))
    ob.rotation_euler=Matrix([view['R'][0],[-v for v in view['R'][1]],[-v for v in view['R'][2]]]).transposed().to_euler()
    ob.data.angle=2*math.atan(640/solution['f'])
    ob['fit_median_px']=view['median_px']
    ob['distortion_k1_not_applied']=solution['k1']
scene.camera=hero
scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.engine='BLENDER_WORKBENCH'
sh=scene.display.shading
sh.light='STUDIO';sh.color_type='MATERIAL';sh.show_cavity=True;sh.cavity_type='BOTH'
sh.show_shadows=False;sh.show_object_outline=False
kit.write_evidence(out/'D104_Evidence.md')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'HCM-UTE_D1-104.blend'),compress=True)
if '--review' in sys.argv:
    for ob,key in [(cc.objects['D104 • Đồng hồ'],'clock'),(hero,'atrium'),(cc.objects['D104 • A5-401'],'class'),(cc.objects['D104 • D1-104'],'dorm'),(cc.objects['L2 • 176 s'],'air'),(cc.objects['D104 • Sân B'],'B')]:
        scene.camera=ob;scene.render.filepath=str(out/'TaiQA'/('Blender-'+key+'.png'));bpy.ops.render.render(write_still=True)
