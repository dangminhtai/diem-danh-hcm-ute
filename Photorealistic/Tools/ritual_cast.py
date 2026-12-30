"""Rebuild the lantern bearer and students: blender -b -t 4 -P Tools/ritual_cast.py.
Blender -Y becomes local +Z in Godot. All dimensions are in metres.
"""
import math
from math import sin, cos, pi, tau
from pathlib import Path
import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
out = Path(__file__).resolve().parents[1] / 'Game/Models/Lantern.glb'
parts = {}


def pigment(name, rgb, rough=.64, metal=0, glow=0):
    m = bpy.data.materials.new(name)
    c = [((x / 255 + .055) / 1.055)**2.4 for x in bytes.fromhex(rgb)]+[1]
    m.diffuse_color = c
    m.use_nodes = True
    pins = m.node_tree.nodes['Principled BSDF'].inputs
    pins['Base Color'].default_value = c
    pins['Roughness'].default_value = rough
    pins['Metallic'].default_value = metal
    if glow:
        pins['Emission Color'].default_value = c
        pins['Emission Strength'].default_value = glow
    return m


silk = pigment('Saffron twill', 'ffc324', .51, glow=.055)
embroider = pigment('Gilt edging', 'ffdf62', .35, .37)
ink = pigment('Black silk', '141722', .52)
bronze = pigment('Bronze', 'c28a38', .38, .72)
oxide = pigment('Oxidised brass', '443025', .43, .54)
leather = pigment('Leather', '593721', .61)
cord = pigment('Scarlet', 'b22f1b')
skin = pigment('Weathered', 'b37552')
lip = pigment('Ear', '8d4c3d')
hair = pigment('Charcoal', '211c1b')
grey = pigment('Silver', 'a29c87')
lens = pigment('Smoked glass', '101019', .16, .3)
paper = pigment('Paper', 'dacdae')
flame = pigment('Mantle', 'ffb335', .2, glow=5)
core = pigment('Filament', 'ffe297', .25, glow=8)
ash = pigment('Ash', '504a49')
coal = pigment('Char', '15151a')
chalk = pigment('Shirt', '68696b')
chalk2 = pigment('Mark', 'cdc5ab', .4, glow=.12)


def add(obj, mat, smooth=True):
    parts.setdefault(group, []).append(obj)
    obj.data.materials.append(mat)
    if smooth:
        for p in obj.data.polygons:
            p.use_smooth = True
    return obj


def mesh(v, f, mat, smooth=True):
    data = bpy.data.meshes.new('section')
    data.from_pydata(v, [], f)
    data.update()
    obj = bpy.data.objects.new('section', data)
    bpy.context.collection.objects.link(obj)
    return add(obj, mat, smooth)


def ball(p, r, mat, n=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=n, ring_count=max(6,n//2), location=p)
    obj = bpy.context.object
    obj.scale = r
    return add(obj, mat)


def rod(a, b, r, mat, end=None, n=10):
    a, b = Vector(a), Vector(b)
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r, radius2=r if end is None else end,
                                    depth=(b-a).length, location=(a+b)/2)
    obj = bpy.context.object
    obj.rotation_euler = (b-a).to_track_quat('Z','Y').to_euler()
    return add(obj, mat)


def stroke(pts, r, mat, n=8):
    for a, b in zip(pts, pts[1:]):
        rod(a, b, r, mat, n=n)


def cloth(rows, mat, folds=0, n=48):
    v, f = [], []
    for z, w, d, y in rows:
        for i in range(n):
            a = tau*i/n
            k = 1+folds*(sin(9*a+z*2)+.46*cos(16*a-z))
            v.append((w*k*sin(a), y-d*k*cos(a), z))
            j = len(v)-1
            h = j+1 if i<n-1 else j+1-n
            if j>=n:
                f.append((j-n,h-n,h,j))
    f += [tuple(reversed(range(n))), tuple(range(len(v)-n,len(v)))]
    return mesh(v,f,mat)


def band(pts, w, mat):
    v = [(x+dx*w,y,z) for x,y,z in pts for dx in (-.5,.5)]
    mesh(v, [(i,i+1,i+3,i+2) for i in range(0,len(v)-2,2)], mat)


def trigram(x,y,z,r,bits,angle=0):
    def p(u,v):
        return x+r*(u*cos(angle)-v*sin(angle)), y, z+r*(v*cos(angle)+u*sin(angle))
    for i in range(3):
        for l,h in ([(-1,-.17),(.17,1)] if bits & (1 << i) else [(-1,1)]):
            v = .41*(i-1)
            mesh([p(l,v-.123), p(h,v-.123), p(h,v+.123), p(l,v+.123)], [(0,1,2,3)], ink, False)


group = 'Mantle'
for s in (-1,1):
    rod((.13*s,.0,.06),(.10*s,0,.77),.062,ink,.082)
    ball((.135*s,-.044,.063),(.073,.154,.058),ink)
    ball((.135*s,-.044,.026),(.074,.155,.024),oxide)
cloth([(.11,.36,.247,.012),(.19,.347,.238,.012)],ink,.083,72)
cloth([(.185,.346,.237,.012),(.32,.324,.214,.004),(.57,.28,.188,0),(.89,.215,.157,0),
       (1.015,.187,.144,0),(1.1,.208,.155,0),(1.3,.235,.171,0),(1.416,.251,.134,.0),
       (1.478,.167,.105,.01),(1.5,.08,.083,0)],silk,.068,72)
for s in (-1,1):
    front=[(.045*s,-.267,.12),(.039*s,-.244,.4),(.027*s,-.197,.78),
           (.022*s,-.165,1.023),(.055*s,-.191,1.26),(.11*s,-.154,1.448),(.09*s,-.038,1.5)]
    band(front,.065,ink)
    stroke([(x+.029*s,y-.003,z) for x,y,z in front],.0035,embroider)
    trigram(s*.15,-.152,1.299,.056,3 if s<0 else 5,.11*s)
    trigram(s*.16,-.169,.699,.071,1 if s<0 else 6,.1*s)
    trigram(s*.192,-.211,.438,.073,2 if s<0 else 4,-.04*s)
    # Wide bell sleeves with a low drape below the wrist.
    a,b,c=(s*.2,.002,1.395),(s*.35,-.038,1.126),(s*.392,-.286,1.134+.152*s)
    ball((s*.215,.01,1.361),(.119,.13,.125),silk)
    rod(a,b,.123,silk,.121)
    v,f=[],[]
    for row,t in enumerate([0,.26,.75,.9,1]):
        for i in range(36):
            p=tau*i/36
            k=cos(p)
            drape=(1-k)*(.08+.064*t)
            wave=.009*cos(8*p-t)
            v.append((b[0]+(c[0]-b[0])*t+(.112+wave)*sin(p),
                      b[1]-.248*t+.046*drape, b[2]+(c[2]-b[2])*t+.103*k-drape))
            j=len(v)-1
            q=j+1 if i!=35 else j-35
            if row:f.append((j-36,q-36,q,j))
    obj = mesh(v,f,silk)
    obj.data.materials.append(ink)
    for face in list(obj.data.polygons)[-36:]:face.material_index=1
    ball((c[0],c[1]+.012,c[2]-.133),(.107,.033,.221),ink)
    ball((c[0],-.32,c[2]),(.049,.084,.056),skin)
    for i in range(4):
        ball((c[0]+.009*s,-.386+i*.022,c[2]-.011),(.04,.015,.04),skin,10)
    ball((c[0]-.032*s,-.355,c[2]+.024),(.023,.042,.027),skin)
cloth([(.952,.21,.17,0),(.984,.212,.174,0),(1.047,.212,.175,0)],embroider,.018)
for s in (-1,1):
    ball((s*.036,-.19,1.),(.055,.028,.034),silk)
    band([(s*.085,-.252,.58+s*.04),(s*.061,-.224,.768),(s*.018,-.209,1.)],.036,embroider)
# Shoulder strap and cloth pouch.
stroke([(-.15,-.084,1.465),(-.097,-.18,1.36),(.044,-.19,1.143),(.245,-.065,.855)],.015,leather)
ball((.245,-.044,.817),(.084,.137,.17),leather)
rod((.235,-.04,.894),(.238,-.04,.948),.09,oxide,.045)
# A sheathed wooden sword.
rod((-.262,.087,.754),(-.522,.24,1.78),.022,oxide)
rod((-.482,.21,1.627),(-.522,.24,1.781),.025,cord)
rod((-.602,.21,1.598),(-.364,.21,1.658),.02,bronze)
for i in range(7):
    t=i/7
    ball((-.489-.033*t,.216+.024*t,1.645+.127*t),(.026,.026,.009),bronze,10)
# Brass bell.
rod((-.392,-.36,.981),(-.392,-.36,.872),.011,bronze)
rod((-.392,-.36,.8),(-.392,-.36,.91),.066,bronze,.018,24)
ball((-.392,-.36,.79),(.017,.017,.021),oxide)
rod((0,0,1.39),(0,0,1.61),.082,skin)
group='Visage'
cloth([(1.466,.047,.044,-.068),(1.49,.069,.078,-.045),(1.541,.088,.094,-.023),
       (1.611,.106,.115,-.003),(1.718,.103,.113,.0),(1.757,.074,.089,0)],skin)
ball((0,.045,1.65),(.115,.094,.134),hair)
for s in (-1,1):
    ball((s*.105,.004,1.586),(.022,.027,.044),skin)
    ball((s*.115,-.015,1.586),(.012,.016,.021),lip)
    ball((s*.097,-.027,1.606),(.013,.04,.076),hair)
    ball((s*.051,-.108,1.621),(.048,.018,.047),bronze,24)
    ball((s*.051,-.113,1.621),(.045,.019,.044),lens,24)
    rod((s*.092,-.114,1.623),(s*.115,.013,1.617),.005,bronze)
    rod((s*.014,-.127,1.657),(s*.086,-.09,1.676),.008,hair,.012)
    rod((s*.008,-.135,1.544),(s*.065,-.112,1.505),.011,hair,.006)
    for i in range(4):
        rod((s*(.029+.017*i),-.105+.007*i,1.502+.017*i),(.023*s,-.093,1.397+.02*i),
            .019,hair,.008)
        rod((s*(.03+.015*i),-.125+.007*i,1.504+.017*i),(.023*s,-.108,1.405+.02*i),.0024,grey,.0009)
rod((-.024,-.12,1.628),(.024,-.12,1.628),.006,bronze)
ball((0,-.113,1.59),(.019,.029,.048),skin)
ball((0,-.13,1.565),(.025,.024,.021),skin)
ball((0,-.121,1.517),(.035,.008,.007),lip)
ball((0,-.084,1.448),(.045,.041,.078),hair)
# Tall folded hat with a black ribbon and embroidered bagua.
cloth([(1.687,.125,.138,.006),(1.723,.126,.136,.006)],ink)
cloth([(1.72,.127,.138,.006),(1.814,.142,.135,.018),(1.931,.13,.123,.028)],silk)
for s in [-1,1]:
    band([(s*.142,.124,1.248),(s*.093,.137,1.591),(s*.089,.106,1.858)],.068,ink)
    stroke([(s*.121,-.044,1.704),(s*.135,-.036,1.826),(s*.116,-.02,1.927)],.005,embroider)
for i in range(8):
    a=tau*i/8
    trigram(-.067*sin(a),-.138,1.819+.067*cos(a),.019,i,a)
def disc(x,y,z,r,mat):
    rod((x,y,z),(x,y-.002,z),r,mat,n=32)
disc(0,-.14,1.82,.043,ink)
disc(0,-.143,1.82,.04,paper)
mesh([(0,-.146,1.82)]+[(.04*cos(i*pi/24),-.146,1.82+.04*sin(i*pi/24)) for i in range(25)],
     [(0,i+1,i+2) for i in range(24)],ink,False)
for s,c,k in [(-1,ink,paper),(1,paper,ink)]:
    disc(.02*s,-.148,1.82,.02,c)
    disc(.02*s,-.151,1.82,.006,k)

group='Lantern'
for s in [-1,1]:
    stroke([(.392,-.36,1.3),(.392+.089*s,-.36,1.213),(.392+.105*s,-.36,1.11)],.006,bronze)
for z,r in [(.808,.109),(.845,.106),(1.069,.107),(1.118,.078)]:
    rod((.392,-.36,z),(.392,-.36,z+.023),r,oxide,r*.91,24)
    rod((.392,-.36,z),(.392,-.36,z+.004),r+.003,bronze,n=24)
rod((.392,-.36,1.089),(.392,-.36,1.124),.11,bronze,.045)
rod((.392,-.36,.86),(.392,-.36,1.07),.075,flame,.072,8)
for i in range(8):
    a=i*pi/4
    x,y=.392+.084*sin(a),-.36+.084*cos(a)
    rod((x,y,.854),(x,y,1.086),.007,oxide)
    ball((x,y,.84),(.006,.006,.006),core,8)
stroke([(.392,-.36,.811),(.392,-.36,.742)],.005,cord)
rod((.392,-.36,.664),(.392,-.36,.757),.017,cord,.006)

# Fabric bunched up around two bent knees for the girl on the bench.
group='Curl'
for s in (-1,1):
    cx=.074*s
    hip=(cx,-.019,.115)
    knee=(cx,-.246,.408+.026*s)
    ankle=(cx,-.273,.064)
    rod(hip,knee,.097,ink,.087,18)
    ball(knee,(.088,.109,.094),ink)
    rod(knee,ankle,.087,ink,.047,16)
    ball((cx,-.316,.043),(.048,.092,.041),ash)
    for j in range(3):
        x=cx+(j-1)*.024
        rod((x,-.354,knee[2]),(x,-.322,.108),.004,coal,.009,6)
cloth([(.013,.166,.136,-.081),(.068,.187,.182,-.108),(.19,.17,.172,-.103),
       (.246,.167,.102,-.163),(.36,.135,.071,-.227)],ink,.078,32)

group='Student'
for s in (-1,1):
    rod((s*.105,0,.058),(s*.088,0,.876),.061,coal,.09)
    ball((.106*s,-.037,.047),(.069,.132,.046),coal,10)
    ball((s*.178,0,1.304),(.091,.102,.087),chalk,10)
    rod((s*.196,0,1.331),(s*.235,-.014,1.051),.081,chalk,.068)
    rod((s*.235,-.014,1.071),(s*.235,-.014,1.056),.07,coal)
    for j in range(4):
        rod((s*.239+.015*j-.022,-.044,.767),(s*.243+.015*j-.022,-.023,.659+abs(j-2)*.01),.009,ash,.006,6)
    ball((s*.239,-.021,.76),(.042,.045,.084),ash,10)
    rod((s*.21,0,1.193),(s*.237,-.021,.852),.05,ash,.044)
cloth([(.783,.185,.134,0),(.975,.174,.111,0),(1.282,.205,.129,0),(1.366,.196,.094,0),(1.421,.082,.083,0)],chalk,.032,16)
stroke([(-.089,-.073,1.398),(0,-.148,1.161),(.085,-.076,1.395)],.008,coal)
band([(0,-.151,1.075),(0,-.151,1.17)],.066,paper)
rod((0,0,1.394),(0,0,1.54),.062,ash)
group='Schoolbag'
cloth([(.874,.113,.064,.163),(.904,.151,.091,.163),
        (1.231,.152,.089,.163),(1.293,.117,.072,.163),(1.321,.043,.044,.163)],coal,0,12)
cloth([(.936,.097,.04,.253),(.957,.123,.05,.253),(1.086,.12,.048,.253),
       (1.117,.086,.036,.253)],ink,0,12)
stroke([(-.106,.281,1.077),(0,.304,1.077),(.106,.281,1.077)],.004,ash)
stroke([(-.033,.139,1.305),(-.031,.138,1.36),(.031,.138,1.36),(.033,.139,1.305)],.01,coal)
rod((-.036,.259,1.199),(.036,.259,1.199),.007,ash,n=6)
for s in (-1,1):
    stroke([(s*.108,.157,1.183),(s*.136,.015,1.403),(s*.141,-.12,1.285),(s*.167,-.024,1.)],.018,ink)
group='Exam'
band([(.264,-.05,.465),(.24,-.047,.762)],.208,paper)
for i in range(4):rod((.19,-.05,.696-i*.022),(.31,-.05,.696-i*.022),.003,ash)
group='StudentHead'
cloth([(1.413,.043,.043,-.049),(1.46,.073,.078,-.029),(1.52,.092,.104,-.012),
       (1.595,.102,.107,-.009),(1.648,.092,.095,.017),(1.69,.032,.052,.019)],ash,0,18)
rod((0,-.115,1.548),(0,-.121,1.511),.008,ash,.014)
for s in (-1,1):
    ball((s*.097,0,1.547),(.015,.017,.029),ash,8)
    rod((s*.031,-.117,1.539),(s*.034,-.106,1.462),.006,hair,.001,5)
    rod((s*.056,-.111,1.542),(s*.059,-.107,1.487),.004,hair,.001,5)
    rod((s*.064,-.109,1.561),(s*.021,-.118,1.571),.013,coal,.008,7)
ball((0,.026,1.598),(.114,.112,.115),coal,14)
for s in (-1,1):
    ball((s*.045,-.112,1.563),(.031,.015,.023),coal,10)
    ball((s*.045,-.126,1.566),(.006,.005,.006),chalk2,8)
ball((0,-.114,1.49),(.019,.013,.043),coal,12)
group='StudentHair'
for s in (-1,1):
    ball((s*.097,.022,1.449),(.034,.103,.229),coal,12)
    for i in range(6):
        rod((s*(.068+i*.007),-.074,1.613),(s*(.078+i*.008),-.066,1.227+.045*cos(i*7)),.01,coal,.004,6)
ball((0,.099,1.411),(.124,.077,.243),coal,12)

for name, pieces in parts.items():
    bpy.ops.object.select_all(action='DESELECT')
    for piece in pieces:piece.select_set(True)
    bpy.context.view_layer.objects.active=pieces[0]
    if len(pieces)>1:bpy.ops.object.join()
    o=pieces[0]
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    o.name=name
bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',export_animations=False,export_cameras=False)
