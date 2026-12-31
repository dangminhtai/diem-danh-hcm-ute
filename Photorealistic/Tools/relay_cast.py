"""Field recording crew, scooter and portable PA for the F1 walk.
blender -b -t 4 -P Photorealistic/Tools/relay_cast.py
Parts are local to their own pivots in metres, facing Godot +Z.
"""
from math import sin, cos, pi, tau
from pathlib import Path
import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
out = Path(__file__).resolve().parents[1] / 'Game/Models/Relay.glb'
parts = {}


def paint(name, value, rough=.62, metal=0):
    shade = [((v/255+.055)/1.055)**2.4 for v in bytes.fromhex(value)] + [1]
    m = bpy.data.materials.new(name)
    m.diffuse_color = shade
    m.use_nodes = True
    pins = m.node_tree.nodes["Principled BSDF"].inputs
    pins['Base Color'].default_value = shade
    pins['Roughness'].default_value = rough
    pins['Metallic'].default_value = metal
    return m


def xyz(a):
    return Vector((a[0], -a[2], a[1]))


def add(mat, smooth=True):
    ob = bpy.context.object
    ob.data.materials.append(mat)
    for face in ob.data.polygons: face.use_smooth = smooth
    parts.setdefault(group, []).append(ob)
    return ob


def oval(p, r, mat, seg=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=max(7,seg//2),location=xyz(p))
    ob = add(mat)
    ob.scale = (r[0], r[2], r[1])
    return ob


def box(p, size, mat, roundness=.0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=xyz(p))
    ob = add(mat,False)
    ob.scale = (size[0],size[2],size[1])
    if roundness:
        bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
        mod = ob.modifiers.new('rolled edge','BEVEL')
        mod.width=roundness
        mod.segments=2
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return ob


def rod(a,b,r,mat,end=None,n=14):
    vec = xyz(b)-xyz(a)
    bpy.ops.mesh.primitive_cone_add(vertices=n,radius1=r,radius2=end if end is not None else r,
                                    depth=vec.length,location=(xyz(a)+xyz(b))*.5)
    ob=add(mat)
    ob.rotation_euler=vec.to_track_quat('Z','Y').to_euler()
    return ob


def line(pts, r, mat):
    for a,b in zip(pts,pts[1:]): rod(a,b,r,mat,n=8)


def tyre(center, radius, width, mat, axis=(1,0,0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=radius,minor_radius=width,major_segments=32,
                                    minor_segments=8,location=xyz(center))
    add(mat).rotation_euler=xyz(axis).to_track_quat('Z','Y').to_euler()


def fabric(rows, mat, n=24):
    pts=[]
    faces=[]
    for k,(y,rx,rz,z) in enumerate(rows):
        for i in range(n):
            t=tau*i/n
            ripple=1+.026*cos(t*9+k*.23)+.012*sin(t*5-k*.53)
            pts.append(xyz((rx*cos(t)*ripple,y,z+rz*sin(t)*ripple)))
            if k:
                u,v=n*(k-1)+i,n*(k-1)+(i+1)%n
                faces.append([u,u+n,v+n,v])
    mesh=bpy.data.meshes.new('seam')
    mesh.from_pydata(pts,[],faces)
    mesh.update()
    ob=bpy.data.objects.new('cloth',mesh)
    bpy.context.collection.objects.link(ob)
    ob.data.materials.append(mat)
    for f in mesh.polygons:f.use_smooth=True
    uv=mesh.uv_layers.new()
    for loop in mesh.loops:
        i=loop.vertex_index
        uv.data[loop.index].uv=(i%n/n,rows[i//n][0]*2)
    parts.setdefault(group,[]).append(ob)


rubber=paint('rubber','141719',.76)
coal=paint('binder','25292e')
steel=paint('iron','878582',.31,.65)
chrome=paint('bracket','c4c8bf',.22,.8)
denim=paint('pants','172435')
tee=paint('fabric','243f51')
vest=paint('hi_vis','e75414')
band=paint('reflective','f5e9b2',.35)
rain=paint('ocher','d69c21',.4)
skin=paint('master_skin','b88161')
red=paint('redink','aa2220')
white=paint('linen','d8d9ca')
lens=paint('visor','0a1316',.18)
amber=paint('signal','ef8729',.33)
shell=paint('bluecoat','1f5764',.32,.33)
ox=paint('bordeaux','792932',.28,.37)
hair=paint('black','141416')
flesh=paint('lips','864537')

# Torso origin at hips. Knees, shoulders, ankles and neck have separate pivots.
group='Vest'
fabric([(-.08,.185,.124,0),(.03,.172,.121,0),(.15,.157,.117,.0),(.32,.193,.135,.008),(.487,.219,.124,0),(.558,.103,.079,0)],vest)
for y,rad,depth in [(.01,.182,.13),(.122,.169,.125),(.36,.211,.144)]:
    fabric([(y,rad,depth,.004),(y+.034,rad,depth,.004)],band)
line([(0,-.047,.128),(0,.327,.15),(0,.539,.098)],.008,coal)
for side in [-1,1]:
    line([(side*.095,.51,.075),(side*.06,.367,.143),(0,.226,.151)],.007,tee)
    box((side*.115,.214,.116),(.099,.088,.02),tee,.008)
box((0,.195,.16),(.115,.082,.007),white)
rod((0,.49,0),(0,.66,0),.07,skin,.062)
box((0,.324,-.146),(.29,.117,.016),tee,.01)
group='CrewHead'
oval((0,.107,.011),(.105,.139,.107),skin,24)
oval((0,.045,.037),(.083,.076,.083),skin)
oval((0,.104,.123),(.015,.026,.018),skin)
oval((0,.053,.12),(.033,.007,.005),flesh)
oval((0,.167,-.014),(.119,.104,.121),hair)
for s in [-1,1]:
    oval((s*.104,.1,0),(.017,.033,.023),skin)
    oval((s*.045,.119,.108),(.02,.009,.009),white)
    oval((s*.044,.118,.115),(.008,.009,.006),lens)
    rod((s*.018,.137,.114),(s*.069,.148,.099),.007,hair)
    oval((s*.113,.114,0),(.024,.047,.041),coal)
    line([(s*.125,.11,0),(s*.123,.209,-.008),(s*.058,.271,0),(0,.278,0)],.011,steel)
    oval((s*.103,.094,-.046),(.018,.09,.055),hair)
oval((0,.214,.002),(.125,.07,.143),tee)
oval((0,.19,.134),(.139,.012,.113),shell)
box((0,.23,.141),(.064,.02,.007),band)
line([(.122,.095,.02),(.103,.049,.086),(.042,.05,.14)],.004,coal)
oval((.042,.05,.14),(.014,.01,.011),coal)
group='Thigh'
rod((0,0,0),(0,-.424,.008),.096,denim,.072)
oval((0,-.39,0),(.076,.095,.081),denim)
group='Shin'
rod((0,.03,0),(0,-.376,0),.074,denim,.05)
oval((0,-.381,.039),(.069,.067,.135),coal)
box((0,-.425,.046),(.139,.025,.274),rubber,.01)
for j in range(3):rod((-.034,-.338,.074+j*.018),(.034,-.338,.074+j*.018),.004,white)
for ghost in [False,True]:
    group='RainArm' if ghost else 'Arm'
    rod((0,0,0),(0,-.299,0),.081,rain if ghost else tee,.057)
    oval((0,0,0),(.08,.069,.083),rain if ghost else tee)
    rod((0,-.197,0),(0,-.218,0),.069,band)
    group='RainHand' if ghost else 'Hand'
    rod((0,.03,0),(0,-.258,0),.058,rain if ghost else skin,.036)
    oval((0,-.296,.005),(.042,.068,.033),coal if ghost else skin)
    for j in range(4):
        rod(((j-1.5)*.017,-.322,.014),((j-1.5)*.016,-.38+.006*abs(j-2),.026),.01,coal if ghost else skin)
group='Coat'
fabric([(-.32,.27,.19,0),(-.12,.222,.16,0),(.21,.185,.145,0),(.45,.237,.158,0),(.55,.154,.12,0)],rain)
line([(0,-.316,.196),(0,.19,.155),(0,.512,.152)],.008,coal)
for y in [.0,.11,.24,.36,.46]:
    oval((0,y,.16),(.013,.013,.01),steel)
group='Hood'
oval((0,.094,-.027),(.154,.206,.169),rain)
oval((0,.081,.094),(.128,.158,.081),hair)
oval((0,.216,.092),(.149,.046,.132),rain)
for s in [-1,1]:line([(s*.107,.06,.139),(s*.1,-.035,.119),(s*.05,-.162,.161)],.004,coal)
# Scooters face +Z. Lid pivots along the front of the luggage box.
group='Bike'
for z in [-.581,.6]:
    tyre((0,.28,z),.225,.052,rubber)
    tyre((0,.28,z),.173,.018,chrome)
    rod((-.082,.28,z),(.082,.28,z),.058,coal)
    for j in range(8):
        a=tau*j/8
        rod((0,.28,z),(0,.28+.166*cos(a),z+.166*sin(a)),.008,steel)
    for s in [-1,1]:
        rod((s*.081,.28,z),(s*.075,.65,z*.69),.024,steel)
oval((0,.577,-.365),(.206,.147,.466),shell,24)
oval((0,.729,-.296),(.195,.079,.394),rubber)
box((0,.273,.022),(.364,.071,.565),coal,.028)
rod((0,.29,.251),(0,.967,.478),.08,shell,.099)
oval((0,.59,.392),(.194,.293,.102),shell)
oval((0,.499,.617),(.108,.062,.226),shell)
oval((0,.969,.468),(.228,.082,.107),shell)
oval((0,.974,.54),(.106,.063,.055),white)
rod((-.343,.99,.478),(.343,.99,.478),.023,coal)
box((0,.599,-.814),(.188,.151,.018),white,.007)
box((0,.704,-.79),(.25,.055,.032),red,.007)
for s in [-1,1]:
    line([(s*.176,.944,.486),(s*.25,1.16,.49),(s*.34,1.21,.48)],.012,steel)
    oval((s*.34,1.21,.48),(.081,.046,.018),chrome)
    box((s*.161,.685,-.771),(.045,.044,.048),amber,.009)
    rod((s*.152,.42,-.2),(s*.102,.03,-.12),.014,steel)
    line([(s*.162,.635,-.357),(s*.202,.81,-.685),(s*.202,.81,-.891)],.021,steel)
box((0,.825,-.729),(.528,.039,.416),coal,.012)
for s in [-1,1]:
    box((s*.249,.932,-.729),(.036,.224,.418),coal,.013)
    box((0,.932,-.729+s*.186),(.48,.218,.037),coal,.012)
box((0,.966,-.951),(.421,.026,.013),band)
group='Lid'
box((0,.017,-.213),(.543,.073,.443),coal,.031)
box((0,.008,-.441),(.16,.044,.022),steel)
for i in range(4): box(((i-1.5)*.093,.057,-.209),(.023,.016,.374),rubber)
group='Radio'
box((0,0,0),(.104,.189,.058),coal,.013)
rod((-.031,.074,0),(-.031,.262,0),.008,rubber,.005)
rod((.032,.086,0),(.032,.112,0),.014,rubber)
box((0,.037,.032),(.085,.041,.006),shell)
box((-.052,.0,0),(.013,.052,.043),red)
for i in range(6):box((0,-.01-.011*i,.036),(.079,.005,.007),steel)
group='Horn'
rod((0,0,-.25),(0,0,-.1),.083,coal)
rod((0,0,-.12),(0,0,.18),.068,white,.235,26)
rod((0,0,.179),(0,0,.182),.22,coal,.22,24)
tyre((0,0,.18),.23,.011,steel,(0,0,1))
rod((0,0,.18),(0,0,.226),.065,white,.043)
group='Cabinet'
box((0,.502,0),(.761,.953,.599),rubber,.026)
box((0,.51,.311),(.687,.891,.035),coal)
for y,r in [(.335,.256),(.774,.104)]:
    tyre((0,y,.33),r,.022,lens,(0,0,1))
    rod((0,y,.326),(0,y,.341),r-.018,hair,n=32)
    oval((0,y,.341),(r*.27,r*.27,.036),coal)
for s in [-1,1]:
    for z in [-.276,.276]:
        rod((.36*s,.03,z),(.36*s,.969,z),.022,steel)
        oval((.303*s,.025,z*.79),(.035,.055,.056),rubber)
    box((s*.38,.53,0),(.03,.101,.193),steel,.013)

for name,objects in parts.items():
    bpy.ops.object.select_all(action='DESELECT')
    for ob in objects:ob.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    bpy.ops.object.join()
    ob=bpy.context.object
    ob.name=name
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_yup=True, export_animations=False)
