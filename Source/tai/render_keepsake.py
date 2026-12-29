"""Fictional D1-104 wall print. No photographic input, all geometry built here.
Run blender -b -t 6 --python-exit-code 1 -P Source/tai/render_keepsake.py
Pass -- --preview as a final argument to inspect the framing in Rebuilt/ first.
"""
from pathlib import Path
import sys, random
import bpy
from mathutils import Vector
from math import cos,sin,pi
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from kit import box, mat, mesh, tube, reset, daylight, evidence, write_evidence

root=Path(__file__).resolve().parents[2]
scratch=root/'Rebuilt'/'Keepsake'
scratch.mkdir(exist_ok=True,parents=True)
preview='--preview' in sys.argv
s=reset(6 if preview else 112,(640,640))
s.render.resolution_percentage=60 if preview else 100
s.cycles.max_bounces=5
s.cycles.use_denoising=False
s.render.image_settings.file_format='PNG'
s.render.image_settings.color_mode='RGB'
s.render.image_settings.compression=85
s.view_settings.exposure=-.45
rng=random.Random(104)
def tone(name,hexcode,**opts):
    rgb=tuple((int(hexcode[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
    return mat(name,rgb,**opts)
navy=tone('Indigo cotton','32455c',sheen=.12)
edge=tone('Piping','697688')
hair=tone('Midnight','221e26',rough=.46)
locks=tone('Chestnut','38252b',rough=.41)
shine=tone('Highlights','573536')
skin=tone('Skin','e79867')
warm=tone('Ochre','f9bb39',sheen=.1)
seam=tone('Hem','c17520')
ivory=tone('Canvas','fff2c7')
brown=tone('Leather','513730')
pale=tone('Canopy','ec6740',trans=.12,emit=(1,.125,.025,1),strength=.39)
dark=tone('Canopy alternate','a73428',emit=(1,.12,.034,1),strength=.15)
rod=tone('Frame','431e27',metal=.45)
gold=tone('Sunlight','ffbc59',emit=(1,.45,.075,1),strength=4)
def ball(name,loc,scale,material,roll=0,n=24):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=n,ring_count=max(7,n//2),location=loc)
    o=bpy.context.object
    o.name=name
    o.scale=scale
    o.rotation_euler.y=roll
    o.data.materials.append(material)
    for p in o.data.polygons:p.use_smooth=True
    return o
def cord(name,pts,r,m):
    return tube(name,pts,r,m,smooth_path=True)

# Evening on the walk between campus wings. The couple have their backs to the lens.
daylight(16,62,sun=8.4,sky=(.83,.71,.68),sky_strength=1.45,size_deg=9)
goldwall=tone('Hành lang','f6c982')
blue=tone('Glazing','558588')
brick=tone('Brick','ce7349')
floor=tone('Paving','bb8a68',rough=.29)
box('Sân',(0,3,-.1),(24,23,.2),floor)
for z in [0,1,2]:
    box('Gallery',(0,6.2,z*1.9+.96),(17,.5,1.92),goldwall)
    box('Shade',(0,5.4,z*1.9+1.86),(17,2.6,.18),ivory)
    box('Parapet',(0,4.23,z*1.9+.35),(17,.24,.70),brick)
    for j in range(-5,6):
        box('Window',(j*1.4,5.91,z*1.9+1.15),(1.1,.15,1.28),blue)
        box('Column',(j*1.4+.7,4.23,z*1.9+1),( .19,.22,2),ivory)
leaf=[tone('Leaves '+str(i),c) for i,c in enumerate(['566937','849933','e2b638','fc9b2e','aec34c'])]
for x in [-1.83,1.73]:
    cord('Tree',[(x,2,.01),(x*.97,2,1.63),(x*1.12,2.1,3.21)],.13,brown)
    for _ in range(65):
        ball('Canopy leaves',(x+rng.uniform(-1.24,1.24),rng.uniform(1.6,3),rng.uniform(1.52,3.83)),(.26,.22,.24),rng.choice(leaf),n=10)
for i in range(54):
    ball('Sun fleck',(rng.uniform(-2,2),rng.uniform(1,3),rng.uniform(.78,3.4)),(.012,)*3,gold,n=8)
for z in [1.15,.91,.68]:
    box('Steel rail',(0,.55,z),(6,.045,.045),brown,bevel=.01)
for x in [-.6,.61]:box('Post',(x,.55,.6),(.04,.05,1.15),brown)
# Two seated upper bodies, a navy sweatshirt and a yellow jacket.
for x,r,h,cloth,angle in [(-.197,.247,1.39,navy,.095),(.188,.213,1.322,warm,-.14)]:
    ball('Torso',(x,.004,1.0),(r,.161,.434),cloth,angle)
    ball('Shoulders',(x,.0,h-.123),(r+.014,.163,.141),cloth,angle)
    ball('Neck',(x*.83,0,h+.012),(.077,.078,.115),skin,angle)
    ball('Hood',(x,-.112,h-.130),(r*.82,.082,.147),cloth,angle)
    ball('Collar',(x,-.061,h-.032),(r*.68,.123,.078),cloth,angle)
    for side in [-1,1]:
        ball('Sleeve',(x+side*(r-.046),.035,h-.322),(.091,.13,.26),cloth,angle-side*.17)
    for k in range(3):
        cord('Seam',[(x-.142,-.173,h-.08-.015*k),(x-.028,-.196,h-.154-.018*k),(x+.125,-.171,h-.093-.015*k)],.0021,edge if x<0 else seam)
# His head tilts right. Her head rests against his. Sculpted, swept hair locks.
ball('Head',(-.138,.007,1.54),(.142,.138,.162),skin,.28)
ball('Hair',(-.147,-.016,1.565),(.151,.151,.171),hair,.29)
ball('Ear',(-.279,.009,1.5),(.023,.028,.043),skin,.12)
for i in range(32):
    a=rng.uniform(-1,1)
    ball('Fringe',(-.155+.108*a,rng.uniform(-.103,.085),1.652-.045*a*a+rng.uniform(-.02,.02)),(.044,.076,.081),hair,-.65+a*.58,n=16)
for i in range(10):
    x=-.225+i*.018
    cord('Taper',[(x,-.112,1.648),(x-.016,-.151,1.55),(x-.007,-.09,1.429)],.007,hair)
ball('Head',(.109,.013,1.451),(.133,.129,.168),skin,-.53)
ball('Hair',(.114,-.019,1.461),(.153,.151,.184),locks,-.51)
ball('Tie',(.216,-.136,1.405),(.064,.055,.054),ivory)
for j in range(16):
    u=(j-7.5)/7.5
    cord('Ponytail',[(.215+u*.032,-.142,1.401),(.27+u*.055,-.197,1.331),(.282+u*.048,-.21,1.182),(.255+u*.029,-.193,1.035+.025*u)],.016 if j%4 else .009,locks if j%4 else shine)
for i in [-1,1]:
    ball('Bow',(.22+i*.044,-.19,1.412),(.051,.021,.026),ivory,-i*.42)
    cord('Ribbon',[(.217,-.207,1.41),(.233+i*.025,-.224,1.363),(.244+i*.035,-.228,1.308)],.007,ivory)
# Backpack and its stitched outer pocket.
for x in [-.362,-.061]:
    cord('Strap',[(x,.014,1.364),(x,-.142,1.319),(x,-.16,1.158),(x,-.162,.94)],.028,brown)
box('Satchel',(-.218,-.202,1.008),(.349,.164,.414),navy,bevel=.075)
box('Pocket',(-.218,-.302,.953),(.281,.085,.173),edge,bevel=.038)
box('Label',(-.218,-.289,1.143),(.076,.01,.037),ivory,bevel=.003)
cord('Zipper',[(-.34,-.341,.987),(-.22,-.347,.99),(-.094,-.342,.987)],.0045,brown)
# Canopy panels share a sloping rim, above the two heads and behind their hairline.
def canopy(a,r):
    return (.045+r*.79*cos(a),.065+r*.80*sin(a),2.115-.29*r**1.9+.09*r*sin(a)-.073*r*cos(a))
cord('Handle',[(.04,.19,1.06),(.045,.065,2.16)],.011,rod)
for i in range(10):
    a=i*pi/5
    pts=[canopy(a,j/10) for j in range(11)]
    cord('Rib',pts,.005,rod)
    ball('Cap',pts[-1],(.009,)*3,rod,n=8)
    verts=[]
    faces=[]
    for row in range(11):
        for col in range(9):
            u=col/8
            x,y,z=canopy(a+u*pi/5,row/10)
            verts.append((x,y,z+sin(u*pi)*.031*row/10))
            if row and col:
                k=row*9+col
                faces.append((k-10,k-1,k,k-9))
    mesh('Gore',verts,faces,dark if i%2 else pale,shade=True,solid=.001)
# Pull her arm around his back.
cord('Sleeve',[(.19,0,1.215),(.075,-.19,1.201),(-.034,-.263,1.216),(-.143,-.303,1.253)],.054,warm)
ball('Cuff',(-.141,-.306,1.25),(.048,.063,.062),seam,.93)
ball('Hand',(-.208,-.296,1.255),(.077,.043,.045),skin,.26)
for j in range(4):
    ball('Finger',(-.254,-.284-.008*j,1.283-.016*j),(.044-.002*j,.019,.012),skin,.22)
# Keep faces anonymous in the small print.
cam=bpy.data.cameras.new('Souvenir')
camera=bpy.data.objects.new('After rain',cam)
s.collection.objects.link(camera)
camera.location=(.28,-2.12,1.51)
camera.rotation_euler=(Vector((-.005,0,1.393))-camera.location).to_track_quat('-Z','Y').to_euler()
camera.rotation_euler.z+=.027
cam.lens=49
cam.dof.use_dof=True
cam.dof.focus_distance=2.04
cam.dof.aperture_fstop=1.8
s.camera=camera
for ob in s.objects:
    evidence(ob,'guessed','Fictional keepsake. Original staging in metres, no photographed subject.')
write_evidence(str(scratch/'evidence.md'))
if not preview:
    s.render.filepath='//../../Photorealistic/Game/UI/keepsake.png'
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'Source/tai/keepsake.blend'),compress=True,relative_remap=False)
s.render.filepath=str(scratch/'preview.png' if preview else root/'Photorealistic/Game/UI/keepsake.png')
bpy.ops.render.render(write_still=True)
