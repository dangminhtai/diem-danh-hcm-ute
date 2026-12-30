"""blender -b -t 5 -P Source/tai/pen_detail.py — render the A5-401 pickup."""
from pathlib import Path
import math,random
import bpy
from mathutils import Vector
root=Path(__file__).resolve().parents[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=72
scene.cycles.use_denoising=False
scene.render.film_transparent=True
scene.render.resolution_x=1920
scene.render.resolution_y=480
scene.render.resolution_percentage=100
scene.render.image_settings.color_mode='RGBA'
scene.render.filepath=str(root/'Photorealistic/Game/UI/ballpoint.png')
scene.view_settings.look='AgX - Medium High Contrast'
scene.world=bpy.data.worlds.new("A5")
scene.world.color=(.14,.17,.21)
r=random.Random(401)
def mat(name,c,rough=.35,metal=.0):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    bs=m.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=(*c,1)
    bs.inputs['Roughness'].default_value=rough
    bs.inputs['Metallic'].default_value=metal
    return m
blue=mat('Cobalt lacquer',(.008,.065,.28),.24,.26)
ink=mat('Grip',(.005,.014,.053),.34)
chrome=mat('Steel',(.58,.64,.69),.2,.86)
white=mat('Ivory',(.69,.70,.65),.33,.07)
blood=mat('Wet blood',(.095,.004,.006),.29)
clot=mat('Dried smear',(.033,.002,.002),.49)
def finish(m,bevel=0):
    ob=bpy.context.object
    ob.data.materials.append(m)
    if bevel:
        b=ob.modifiers.new('Polished edge','BEVEL')
        b.width=bevel
        b.segments=3
        ob.modifiers.new('Normal','WEIGHTED_NORMAL')
    return ob
def tube(a,b,r1,r2,m,edge=.035):
    bpy.ops.mesh.primitive_cone_add(vertices=96,radius1=r1,radius2=r2,depth=b-a,location=((a+b)/2,0,0),rotation=(0,math.pi/2,0))
    return finish(m,edge)
def oval(p,scale,m):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=14,location=p)
    ob=finish(m)
    ob.scale=scale
    for poly in ob.data.polygons:poly.use_smooth=True
def streak(points,thick,m):
    data=bpy.data.curves.new('Stroke','CURVE')
    data.dimensions='3D'
    data.bevel_depth=thick
    data.bevel_resolution=4
    sp=data.splines.new('BEZIER')
    sp.bezier_points.add(len(points)-1)
    for b,p in zip(sp.bezier_points,points):
        b.co=p[:3]
        b.radius=p[3]
        b.handle_left_type=b.handle_right_type='AUTO'
    o=bpy.data.objects.new('Stroke',data)
    scene.collection.objects.link(o)
    data.materials.append(m)
tube(-6.9,-6.57,.045,.102,chrome,.009)
tube(-6.58,-5.53,.101,.46,chrome)
tube(-5.54,-2.03,.46,.46,ink)
for i in range(16):
    a=-5.49+i*.211
    tube(a,a+.142,.479,.479,blue,.024)
tube(-2.11,-1.91,.488,.488,chrome)
tube(-1.92,4.2,.472,.422,white)
tube(4.18,4.39,.444,.444,chrome)
tube(4.38,6.14,.445,.398,blue)
tube(6.13,6.3,.388,.374,chrome)
tube(6.27,6.81,.303,.296,blue,.09)
streak([(5.97,0,.31,1),(5.74,0,.647,1),(4.74,0,.683,1),(2.29,0,.665,.72),(2.15,0,.54,.64)],.087,chrome)
oval((2.16,0,.564),(.127,.083,.094),chrome)
for x in (3.83,3.94,4.05):tube(x,x+.045,.431,.431,blue,.005)
bpy.ops.object.text_add(location=(.62,-.409,.251),rotation=(1.05,0,0))
o=bpy.context.object
o.data.body='0.5     BALLPOINT'
o.data.size=.217
o.data.align_x='CENTER'
finish(blue)
# The stain follows the conical nib and fills the grooves of the grip.
def rad(x):
    return .098+.356*max(0,min(1.06,x+6.58)) if x< -5.53 else (.476 if x< -1.91 else .471-(x+1.91)*.008)
def surf(x,a,depth=0):
    h=rad(x)+depth
    return x,-h*math.cos(a),h*math.sin(a)
for i in range(11):
    x=r.uniform(-6.72,-5.18)
    length=r.uniform(1.49,4.07)
    a=r.uniform(-.67,1.45)
    pts=[]
    for j in range(17):
        a+=r.uniform(-.19,.19)
        pts.append((*surf(x+length*j/16,a,-.021),r.uniform(.65,1.3)*(1-j/17)))
    streak(pts,r.uniform(.049,.125),blood if i%4 else clot)
for i in range(72):
    x=-6.69+r.random()**2*7.48
    a=r.uniform(-.79,1.74)
    w=r.uniform(.009,.065) if x< -2.8 else r.uniform(.006,.028)
    oval(surf(x,a), (w*r.uniform(1,3.4),w,w),blood if i%3 else clot)
# Incomplete ridges at the edge of the wiped thumbprint.
for j in range(11):
    pts=[]
    for k in range(14):
        a=-1.15+.167*k
        x=-1.71+.541*math.sin(a)+.025*j
        y=.6*math.cos(a)-.061*j
        pts.append((*surf(x,y,.008),r.uniform(.23,.93)))
    streak(pts,.011 if j%3 else .019,clot if j%4 else blood)
for j in range(4):
    streak([(*surf(-1.5+k*.093,-.09+j*.053+k*.016,.009),1-k*.065) for k in range(15)],.019,blood)
def aim(ob):
    ob.rotation_euler=(-ob.location).to_track_quat('-Z','Y').to_euler()
for pos,w,h,power,col in [((-5,-4,4),3,1.8,440,(1,.87,.74)),((1,3,3),6,.82,350,(.6,.86,1)),((-6,-1,-4),4,.46,55,(1,.43,.28))]:
    bpy.ops.object.light_add(type='AREA',location=pos)
    ob=bpy.context.object
    ob.data.shape='RECTANGLE'
    ob.data.size=w
    ob.data.size_y=h
    ob.data.energy=power
    ob.data.color=col
    aim(ob)
bpy.ops.object.camera_add(location=(-3,-24,8))
scene.camera=bpy.context.object
aim(scene.camera)
scene.camera.data.lens=61
(root/'Rebuilt').mkdir(exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Rebuilt/A5-401_Ballpoint.blend'))
bpy.ops.render.render(write_still=True)
