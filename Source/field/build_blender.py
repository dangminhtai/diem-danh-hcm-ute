"""Local Blender authoring scene. Run with --background --factory-startup.
Real photographs are viewport references only, never rendered or baked to GLB.
"""
from pathlib import Path
import bpy, math, json, re
from mathutils import Matrix, Vector
import numpy as np

here=Path(__file__).resolve().parent
base=here.parents[1]
out=base/'Rebuilt'
out.mkdir(exist_ok=True)
photos=out/'refs'
game=base/'Photorealistic/Game'
models=game/'Models'
read=lambda p: json.loads(p.read_text('utf8'))
geo=read(here/'footprints.json')
fig=read(here/'alignment.json')
meta=read(models/'Grounds.json')
entry=read(models/'Campus.json')
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.name='HCM-UTE | 01 Võ Văn Ngân'
scene.unit_settings.system='METRIC'
scene.unit_settings.length_unit='METERS'
scene['source']=geo['attribution']
scene['datum']='A1 / WGS84 '+str(geo['origin'])+' / +6° from east. Z up. Distances inferred.'
scene['limits']='No field measurements. Press Numpad 7 for plan. Enable REF collections separately.'
def col(label,ref=False):
    c=bpy.data.collections.new(label)
    scene.collection.children.link(c)
    if ref:c.hide_render=True;c.hide_viewport=True
    return c
main=col('01  |  A1 • Cổng chính và sân trước')
hall=col('02  |  Giảng đường và thư viện')
east=col('03  |  Khu F và sân bóng')
west=col('04  |  Khu E và xưởng')
roads=col('05  |  Hạ tầng, lối đi và cổng phụ')
trees=col('06  |  Cây xanh • vị trí ước lượng')
signs=col('07  |  Biển hiệu')
lights=col('08  |  Ánh sáng đêm')
cams=col('09  |  Góc nhìn')
lines=col('REF 1  |  OSM • đường bao và tim đường',True)
diagram=col('REF 2  |  Hình 1 • căn theo 10 mốc',True)
deltas=col('REF 3  |  Sai khác giữa hai nguồn',True)
refs=col('REF 4  |  Ảnh tour • đối chiếu tại chỗ',True)
def link(ob,target):
    for c in list(ob.users_collection):c.objects.unlink(ob)
    target.objects.link(ob)
def move_origin(ob):
    mn,mx=(Vector(f(v[i] for v in ob.bound_box) for i in range(3)) for f in [min,max])
    centre=(mn+mx)/2;centre.z=mn.z
    ob.data.transform(Matrix.Translation(-centre))
    ob.matrix_world=ob.matrix_world@Matrix.Translation(centre)
def objects(name):
    old=set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(models/(name+'.glb')),import_pack_images=False,merge_vertices=False)
    return [o for o in bpy.data.objects if o not in old and o.type=='MESH']
for layer in ('Grounds','Campus'):
    for o in objects(layer):
        n=o.name
        t=main if layer=='Campus' else hall
        if layer=='Grounds':
            if n.startswith(('Road','Terrain','Boundary','B_Gate','GateB','Lamp','Park_CD')):t=roads
            elif n.startswith(('Parking','Football','F1','Viet','KHUNG','ĐỘNG','ĐIỆN','THỰC','MAKER','NHIỆT','CƠ_')):t=east
            elif n.startswith(('E','IN','HÀN','Canteen','Shop','Moving','Tennis')):t=west
            elif n.startswith('A_Gate'):t=main
        link(o,t)
        move_origin(o)
        o['reference']=meta['refs'].get(n,'023/079 + press image or gameplay props' if layer=='Campus' else 'Shape inferred')
        o['accuracy']='interpreted • no direct measurement'
# Trim the engine's rectangular collision apron to the surveyed outline
# for the Blender model. The bay on Võ Văn Ngân remains a separate surface.
floor=bpy.data.objects['Terrain']
floor.data.clear_geometry()
floor.matrix_world=Matrix.Identity(4)
floor.data.from_pydata([(x,-z,-.012) for x,z in geo['ways']['218273808']['points'][:-1]],[],[list(range(26))])
floor.data.materials.clear()
groundmat=bpy.data.materials.new('Courtyard concrete')
groundmat.use_nodes=True
groundmat.diffuse_color=(.26,.28,.27,1)
floor.data.materials.append(groundmat)
floor.data.update()
streetmesh=bpy.data.meshes.new('Võ Văn Ngân')
streetmesh.from_pydata([(-86,-167,-.024),(55,-167,-.024),(55,-122,-.024),(-86,-136,-.024)],[],[[0,1,2,3]])
streetmesh.materials.append(bpy.data.materials['asphalt'])
street=bpy.data.objects.new('Võ Văn Ngân • đoạn trước trường',streetmesh);roads.objects.link(street)
# A linked tree mesh gives repeatable canopy scale without duplicating geometry.
with bpy.data.libraries.load(str(base/'HCM_UTE.blend'),link=False) as (src,dst):
    dst.objects=[n for n in src.objects if n in ('CayTanRong_0','CayTanRong_1','CayTanRong_2')]
library=[o for o in dst.objects if o]
assert library
for i,(kind,x,h,z,yaw) in enumerate(meta['prop']+entry['prop']):
    if kind!='tree':continue
    o=bpy.data.objects.new('Cây %03d'%i,library[i%len(library)].data)
    o.location=(x,-z,0);o.rotation_euler.z=yaw;o.scale=(h,h,h)
    trees.objects.link(o)
def rgb(hx):return tuple((v/255)**2.2 for v in bytes.fromhex(hx))+(1.,)
color={'asphalt':'515658','cement':'bebdb7','glass':'133442','iron':'424747','metal':'7a868a','stucco':'dbddcf','brick':'b86a49','file':'164459','tile':'c6c2ab','ground':'51724a','table':'ac7840','lampcold':'b2f9fd','sheet':'e4e6d9','redink':'ad2627','enamel':'d2d9db','window':'dbbc89','ink':'101c24','leaf1':'476038','door':'5d4939','lit_red':'ff261c','lit':'ffd6a2','lampwarm':'ffc47a','chrome':'aeb7b9','rust':'975740','paint':'76ab99','ivory':'fff3d9','amber':'f5c58a'}
color.update({'M_grass':'649543','M_floor':'bfbbaa','M_pave':'dabda7','M_clay':'c78d6b','M_panel':'d6d9d1','M_roof':'83958e','M_chalk':'fcfaf5','M_g7':'488281','M_g8':'25585f','M_g3':'388b80','M_g2':'529c91','M_g1':'22605c','metal':'95a4a6','M_dark':'262b2e','M_brick':'bc643a','Courtyard concrete':'92948a'})
def paint(name):
    m=bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.diffuse_color=rgb(color.get(name,'f8f3dd'))
    return m
for m in list(bpy.data.materials):
    name=m.name.split('.')[0]
    if name in color:m.diffuse_color=rgb(color[name])
    if not m.use_nodes:continue
    nodes=m.node_tree.nodes
    p=next((v for v in nodes if v.type=='BSDF_PRINCIPLED'),None)
    if not p:continue
    p.inputs['Base Color'].default_value=m.diffuse_color
    if name in ('glass','sea') or re.match('M_g[0-9]',name):
        p.inputs['Metallic'].default_value=.42
        p.inputs['Roughness'].default_value=.18
    if name in ('window','lampcold','lampwarm','lit_red','M_lamp','lit'):
        p.inputs['Emission Color'].default_value=m.diffuse_color
        p.inputs['Emission Strength'].default_value=2.5
    texture={'ground':'ground','asphalt':'road','cement':'cement','tile':'tile','table':'oak','brick':'brick','metal':'metal','stucco':'stucco','M_brick':'brick','M_chalk':'stucco','M_pave':'pave'}.get(name)
    if texture:
        tex=nodes.new('ShaderNodeTexImage')
        tex.image=bpy.data.images.load(str(game/'Materials'/(texture+'_diff.jpg')),check_existing=True)
        tex.location=(-640,320)
        mix=nodes.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=.57
        mix.inputs[1].default_value=m.diffuse_color;mix.location=(-260,300)
        m.node_tree.links.new(tex.outputs[0],mix.inputs[2]);m.node_tree.links.new(mix.outputs[0],p.inputs[0])
font=bpy.data.fonts.load(str(game/'Typography/BeVietnamPro-Bold.ttf'))
def text_at(text,loc,size,c,mat,rot=(0,0,0)):
    t=bpy.data.curves.new(text,'FONT');t.body=text;t.font=font;t.size=size;t.align_x='CENTER';t.align_y='CENTER'
    t.materials.append(paint(mat))
    ob=bpy.data.objects.new(text,t);c.objects.link(ob);ob.location=loc;ob.rotation_euler=rot
    return ob
for text,x,y,z,size,mat,yaw,ang,*_ in meta['sign']+entry['sign']:
    text_at(text,(x,-z,y),size*1.36,signs,mat,(math.pi/2+ang,0,yaw))
def path(name,coords,width,mat,c):
    cu=bpy.data.curves.new(name,'CURVE')
    cu.dimensions='3D';cu.bevel_depth=width;cu.bevel_resolution=1
    sp=cu.splines.new('POLY');sp.points.add(len(coords)-1)
    for p,co in zip(sp.points,coords):p.co=(*co,1)
    cu.materials.append(paint(mat))
    ob=bpy.data.objects.new(name,cu);c.objects.link(ob);ob.show_in_front=True
    ob.color=paint(mat).diffuse_color
    return ob
for kind,ways in geo['groups'].items():
    for key in ways:
        w=geo['ways'][str(key)]
        o=path((w['name'] or kind)+' • '+str(key),[(x,-z,.17) for x,z in w['points']],.49 if kind=='boundary' else .23,{'boundary':'redink','roads':'lampcold','footprints':'amber'}[kind],lines)
        o['source']='https://www.openstreetmap.org/way/'+str(key)
for row in fig['checks']:
    x,z=row['road'];u,v=row['figure'];gate=row['gate']
    o=path('Cổng '+gate,[(x,-z,54),(u,-v,54)],.49,'redink',deltas)
    o['difference_m']=row['difference_m']
    for a,b,mat in [(x,z,'lampcold'),(u,v,'amber')]:
        path(gate+' / '+mat,[(a+1.32*math.cos(i*math.pi/10),-b+1.32*math.sin(i*math.pi/10),54) for i in range(21)],.35,mat,deltas)
    text_at('%s   %.2f m'%(gate,row['difference_m']),(x,-z+6.2,54),4.2,deltas,'redink')

# Non-rendering image guide. Preserve the affine shear in the four corner positions.
mapfile=photos/'map_large.jpg'
if mapfile.exists():
    img=bpy.data.images.load(str(mapfile))
    H=1160*img.size[1]/img.size[0]
    points=[]
    for u,v in [(0,H),(1160,H),(1160,0),(0,0)]:
        x,z=np.array([u,v,1])@np.array(fig['affine'])
        points.append((x,-z,53.0))
    mesh=bpy.data.meshes.new('Fig1_plane')
    mesh.from_pydata(points,[],[(0,1,2,3)])
    uv=mesh.uv_layers.new()
    for a,b in zip(uv.data,[(0,0),(1,0),(1,1),(0,1)]):a.uv=b
    overlay=bpy.data.objects.new('Tạp chí Xây dựng 2025 • Hình 1',mesh);diagram.objects.link(overlay)
    mat=bpy.data.materials.new('REF | Fig. 1');mat.use_nodes=True
    mat.surface_render_method='BLENDED'
    p=mat.node_tree.nodes.get('Principled BSDF')
    p.inputs['Alpha'].default_value=.36
    tex=mat.node_tree.nodes.new('ShaderNodeTexImage');tex.image=img
    mat.node_tree.links.new(tex.outputs[0],p.inputs[0]);mesh.materials.append(mat)
    mat.node_tree.nodes.active=tex;overlay.hide_render=True
    overlay['source']='https://tapchixaydung.vn/ • Hình 1. Open Material Preview for opacity.'
def camera(label,pos,target,angle=80,ortho=0,photo=None):
    cam=bpy.data.cameras.new(label);cam.angle=math.radians(angle)
    cam.clip_end=1900
    ob=bpy.data.objects.new(label,cam);cams.objects.link(ob);ob.location=pos
    ob.rotation_euler=(Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()
    if ortho:cam.type='ORTHO';cam.ortho_scale=ortho
    if photo and (photos/photo).exists():
        bg=cam.background_images.new();bg.image=bpy.data.images.load(str(photos/photo),check_existing=True)
        bg.alpha=.41;bg.display_depth='FRONT';bg.frame_method='FIT';cam.show_background_images=False
        ob['reference']=photo+' • estimated view, not a calibrated camera'
        emp=bpy.data.objects.new('REF '+label,None)
        emp.empty_display_type='IMAGE';emp.data=bg.image;emp.empty_display_size=9
        emp.location=(pos[0],pos[1],pos[2]+8);emp.rotation_euler=ob.rotation_euler;refs.objects.link(emp)
    return ob
top=camera('00 • Mặt bằng',(-26,105,695),(-26,105,0),ortho=615)
top.rotation_euler=(0,0,0)
overview=camera('01 • Toàn cảnh', (293,-537,537),(-19,80,0),ortho=791)
fit=read(here/'aerial.json')
x,y,z=fit['position']
hero=camera('02 • Từ đường Võ Văn Ngân',(x,y,z),(x,y+100,z-100*math.tan(fit['pitch_rad'])),fit['fov_deg'],photo='sky.png')
hero['reference']='P03 • estimated from 16 landmarks in 2024 image'
hero['fit_rmse_px_at_800']=fit['rms_px']
camera('03 • Cổng A',(-25.7,-138.2,1.66),(-25.7,-127,2.75),90,photo='023_f.webp')
camera('04 • Sân giữa A2 và A3',(-22,-.64,1.6),(-55,-.64,2.6),90,photo='038_r.webp')
camera('05 • Cổng B',(74,313,1.65),(91,313,1.8),90,photo='053_f.webp')
camera('06 • Cơ khí',(-166,-2,1.66),(-166,16,3.74),90,photo='134_f.webp')
camera('07 • Sân B',(2,210,1.7),(5,232,2.5),90,photo='070_b.webp')
camera('08 • Sân A',(4,137,1.65),(-10,137,2.21),90,photo='103_r.webp')
camera('09 • F1',(81,85,1.7),(101,102,6.7),90,photo='092_r.webp')
def bulb(name,pos,hue,power,r=1,sun=False):
    data=bpy.data.lights.new(name,'SUN' if sun else 'POINT')
    data.color=rgb(hue)[:3];data.energy=power
    if not sun:data.shadow_soft_size=r
    o=bpy.data.objects.new(name,data);lights.objects.link(o);o.location=pos
    return o
moon=bulb('Trăng',(-160,-210,310),'a6caf4',1.12,sun=True)
moon.rotation_euler=(.65,-.45,-.81)
moon.data.angle=.21
for x,y,z,t,power,radius,*drop in entry['light']+meta['light']:
    c={'red':'ff593d','teal':'69f8f0','sick':'bdfeed','moon':'b0d6ff','amber':'ffb558','warm':'ffcc7d'}.get(t,'ffdbb0')
    bulb('Đèn · '+t,(x,-z,y-.16),c,power*46,.31)
scene.world=bpy.data.worlds.new('02:17')
scene.world.color=(.016,.027,.057)
scene.world.use_nodes=True
scene.world.node_tree.nodes.get('Background').inputs[0].default_value=(.012,.026,.053,1.)
scene.render.engine='CYCLES';scene.cycles.samples=18;scene.cycles.use_denoising=True
scene.cycles.max_bounces=3
scene.view_settings.view_transform='AgX'
scene.view_settings.exposure=.45
scene.render.resolution_percentage=100
scene.render.resolution_x=1920;scene.render.resolution_y=1279
scene.camera=hero
bpy.ops.object.select_all(action='DESELECT')
def shading(st):
    st.light='STUDIO';st.color_type='MATERIAL';st.show_shadows=True
    st.show_cavity=True;st.cavity_type='BOTH'
    st.curvature_ridge_factor=1.18;st.curvature_valley_factor=1.28
    st.background_type='WORLD'
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type!='VIEW_3D':continue
        space=area.spaces.active;space.clip_end=2000
        space.overlay.show_floor=False;space.overlay.show_extras=False;space.overlay.show_cursor=False
        space.overlay.show_relationship_lines=False
        space.region_3d.view_rotation=overview.rotation_euler.to_quaternion()
        space.region_3d.view_distance=612;space.region_3d.view_location=(-18,75,0)
        space.region_3d.view_perspective='ORTHO';shading(space.shading)
notes=bpy.data.texts.new('ĐỌC TRƯỚC • HCM-UTE')
notes.write("""Cơ sở 01 Võ Văn Ngân • Đối chiếu hình học ngoại cảnh, không phải hồ sơ đo đạc.
Giữ bản gốc HCM_UTE.blend làm đối chứng. Cảnh này dùng mét, tâm A1 làm gốc.
Bật biểu tượng màn hình trong Outliner (Filter / Restriction Toggles) cho từng nhóm REF.
REF 1  Đường bao, tim đường, khối nhà © OpenStreetMap contributors, ODbL.
REF 2  Sơ đồ 2025 được căn bằng 10 mốc. Xem bằng Material Preview từ trên xuống.
REF 3  Chênh lệch của năm cổng. Màu lam là đường, màu vàng là sơ đồ. Cổng F cần kiểm tra lại.
REF 4  Ảnh đối chiếu. Bật Extras để xem hoặc chọn một camera và bật Background Images.
Ảnh chỉ dùng cho viewport ở máy này. Camera ước lượng, chưa hiệu chuẩn tiêu cự.
Các nhóm 01–07 cùng hình học với game. Biển, đèn, cây và bố trí bàn ghế được diễn giải.
Chi tiết theo hình chụp, tuyến di chuyển và các điểm chưa đủ nguồn trong Source/field/README.md.
https://www.openstreetmap.org/copyright
""")
# Keep local photos outside of the export. References remain relative to refs/.
bpy.context.preferences.filepaths.save_version=0
for im in list(bpy.data.images):
    if not im.filepath or im.packed_file:continue
    if 'refs' not in im.filepath and Path(im.filepath).exists():im.pack()
font.pack()
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(out/'HCM-UTE_Field.blend'),relative_remap=True)
print('FIELD FILE',len(scene.objects),len(bpy.data.meshes),len(lines.objects),len(cams.objects),flush=True)
scene.render.engine='BLENDER_WORKBENCH'
scene.view_settings.view_transform='Standard'
scene.view_settings.exposure=.6
shading(scene.display.shading)
scene.display.render_aa='8'
scene.display.light_direction=(.5,.39,.74)
scene.display.shading.shadow_intensity=.27
scene.render.image_settings.file_format='PNG'
for camera,filename,w,h in [(overview,'Campus_Overview',1700,1550),(top,'Campus_Plan',1550,1550),(hero,'Campus_A1',1920,1279)]:
    scene.render.resolution_x=w;scene.render.resolution_y=h
    scene.camera=camera
    scene.render.filepath=str(out/(filename+'.png'))
    bpy.ops.render.render(write_still=True)
