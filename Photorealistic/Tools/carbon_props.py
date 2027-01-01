"""Contact geometry for Liên thứ hai. Run in Blender 5 with --background --python.
Coordinates below are metres in Godot's frame, +Y up, +Z toward the viewer.
"""
from pathlib import Path
import math
from math import cos, sin, tau, pi
import bpy
import bmesh
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
out = Path(__file__).resolve().parents[1] / "Game/Models/Carbon.glb"
groups = {}


def paint(name, code, roughness=.68):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    shader = mat.node_tree.nodes["Principled BSDF"]
    shade = [((value/255+.055)/1.055)**2.4 for value in bytes.fromhex(code)]+[1]
    mat.diffuse_color = shade
    shader.inputs["Base Color"].default_value = shade
    shader.inputs["Roughness"].default_value = roughness
    return mat


wax = paint("cold_skin", "ac9280")
dead = paint("numb", "81786b")
clot = paint("under_nail", "522221", .42)
blood = paint("dried_ink", "721c13", .32)
nail = paint("nail_plate", "a19283", .32)
sallow = paint("grasp", "423a38", .57)
black = paint("hollow", "0c0d0d")
coat = paint("rain_yellow", "b5831b", .41)
weld = paint("pvc_weld", "73501a", .48)
gold = paint("pvc_light", "d39a2a", .44)
grime = paint("rain_streak", "483321", .57)
boot = paint("sole", "202527")
seam = paint("linen_cuff", "645e56")
cotton = paint("damp_cotton", "585d59", .85)


def mesh(part, points, faces, mat):
    data = bpy.data.meshes.new(part)
    data.from_pydata([(x,-z,y) for x,y,z in points], [], faces)
    data.materials.append(mat)
    bm = bmesh.new()
    bm.from_mesh(data)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(data)
    bm.free()
    data.update()
    for poly in data.polygons:
        poly.use_smooth = True
    ob = bpy.data.objects.new(part, data)
    bpy.context.collection.objects.link(ob)
    groups.setdefault(part, []).append(ob)


def sweep(part, rings, mat, n=16, up=False, fold=0., bend_finger=False):
    """Elliptical sections along Z (hand) or Y (poncho)."""
    pts, faces = [], []
    for j,(x,y,z,rx,ry) in enumerate(rings):
        for k in range(n):
            a = tau*k/n
            w = 1.+fold*(sin(9*a+.14*j)+.35*sin(16*a-j*.19)+.3*sin(5*a+j*.3))
            px, py = w*rx*cos(a), w*ry*sin(a)
            if bend_finger:
                p,q = rings[max(0,j-1)],rings[min(len(rings)-1,j+1)]
                angle=math.atan2(p[1]-q[1],q[2]-p[2])
                pts.append((x+px,y+py*cos(angle),z+py*sin(angle)))
            else:
                pts.append((x+px,y,z+py) if up else (x+px,y+py,z))
            if j:
                b = (j-1)*n+k
                c = (j-1)*n+(k+1)%n
                faces.append((b,c,c+n,b+n))
    faces.extend([tuple(range(n)), tuple(range(len(pts)-n, len(pts)))])
    mesh(part, pts, faces, mat)


def tube(part, path, mat, n=10):
    pts, faces = [], []
    line = [Vector(v[:3]) for v in path]
    ax = Vector((0,1,0))
    for j,p in enumerate(line):
        v = (line[min(j+1,len(line)-1)]-line[max(0,j-1)]).normalized()
        if abs(v.dot(ax))>.994:
            ax = Vector((1,0,0))
        u = v.cross(ax).normalized()
        ax = u.cross(v).normalized()
        for k in range(n):
            a = tau*k/n
            pts.append(p+path[j][3]*(u*cos(a)+ax*sin(a)))
            if j:
                b = (j-1)*n+k
                c = (j-1)*n+(k+1)%n
                faces.append((b,c,c+n,b+n))
    faces.extend([tuple(range(n)),tuple(range(len(pts)-n,len(pts)))])
    mesh(part, pts, faces, mat)


def reaching(name, skin, stained):
    sweep(name, [(0,0,-.28,.042,.035),(0,0,-.17,.04,.031),(0,0,-.075,.032,.025),
                 (0,0,-.012,.029,.021),(0,0,.002,.03,.018),
                 (-.002,.001,.022,.036,.019),(-.003,.001,.054,.042,.018),
                 (0,.001,.081,.041,.014),(0,.001,.094,.034,.009)],skin,28)
    for i,(x,length,dx,sag) in enumerate([(-.029,.084,-.015,.006),(-.009,.092,-.004,0.),
                                           (.011,.085,.009,.004),(.030,.068,.024,.008)]):
        width = [.0102,.0103,.0095,.0083][i]
        def at(k):
            if name == "Hush" and i != 0 or name in ("TaiGrip","TaiHalf"):
                # Three phalanges. Rotate the cross-section below with the
                # fingertip so it retains its volume around the radio grip.
                bend = (.54 if name == "TaiHalf" else 1.) * (.88 + i * .045)
                segments = ((.46, .78), (.31, 2.01), (.23, 2.74))
                y,z = .002,.082
                for fraction, angle in segments:
                    amount = max(0,min(k,fraction))*length
                    y -= amount*sin(angle*bend)
                    z += amount*cos(angle*bend)
                    k -= fraction
                return x+dx*.15, y, z
            return (x+dx*k, .002+.006*sin(k*pi)-sag*k-.009*k**3, .082+length*k)
        rings = [(*at(k),width*r,width*r*.91) for k,r in
                 [(0,1.04),(.16,1.02),(.38,.91),(.47,.94),(.54,.89),(.69,.78),
                  (.77,.81),(.87,.78),(.94,.71),(.99,.48),(1,.18)]]
        sweep(name, rings, skin, bend_finger=True)
        tip = math.atan2(at(.8)[1]-at(.98)[1],at(.98)[2]-at(.8)[2])
        sweep(name, [(at(k)[0],at(k)[1]+.006*cos(tip),at(k)[2]+.006*sin(tip),w,.0015)
                     for k,w in [(.8,.0031),(.87,.0055),(.96,.0046),(.98,.0021)]],
                     clot if stained and i in (0,2) else nail,bend_finger=True)
        tube(name,[(.43*x,.017,.02,.0014),(x*.86,.019,.054,.0018),(x,.015,.081,.001)],skin,7)
        if stained and i in (0,1):
            tube(name,[(at(k)[0]+.002*sin(k*31),at(k)[1]+.008,at(k)[2],a)
                       for k,a in [(.45,.0007),(.59,.0021),(.71,.0013),(.82,.0025)]],blood,7)
    curl={"TaiHalf":.54,"TaiGrip":1.}.get(name,0.)
    tube(name,[(-.023,-.002,.022,.016),(-.039,-.003,.041,.014),(-.057+.012*curl,-.007-.012*curl,.057,.0115),
               (-.065+.023*curl,-.013-.023*curl,.075-.018*curl,.010),(-.07+.044*curl,-.017-.026*curl,.089-.031*curl,.008),
               (-.069+.048*curl,-.018-.025*curl,.094-.034*curl,.004)],skin,16)
    sweep(name,[(0,0,-.31,.046,.041),(0,0,-.22,.054,.047),(0,0,-.141,.046,.042),
                (0,0,-.118,.039,.036),(0,0,-.111,.042,.034),(0,0,-.087,.039,.031)],
          coat if name.startswith("Tai") else cotton,28,fold=.066)
    sweep(name,[(0,0,-.102,.041,.034),(0,0,-.096,.042,.034)],seam,28)
    if stained:
        for k in range(4):
            z = -.014-.014*k
            tube(name,[(-.029,.008,z,.0014),(-.014,.019,z+.005,.0023),
                       (.006,.021,z+.003,.0015),(.022,.016,z-.003,.0007)],clot,7)


reaching("Reach", wax, True)
reaching("Knocker", dead, False)
reaching("Hush", dead, False)
skin = paint("rain_skin", "bd8865")
reaching("TaiReach", skin, False)
reaching("TaiHalf", skin, False)
reaching("TaiGrip", skin, False)
# A dark hand curling over the wrist from the opposite side.
tube("Grip",[(.046,.004,-.34,.047),(.033,.023,-.22,.04),(.025,.03,-.113,.033),
             (.02,.039,-.042,.027),(.003,.031,-.027,.026)],sallow,20)
for i in range(4):
    z = -.065+.018*i
    tube("Grip",[(.012,.044,z,.013),(-.011,.037,z,.011),(-.029,.024,z+.004,.009),
                 (-.036,.003,z+.004,.008),(-.032,-.011,z+.006,.007),
                 (-.024,-.016,z+.005,.004)],sallow,12)
tube("Grip",[(.016,.041,-.045,.012),(.037,.021,-.027,.011),(.031,0,.005,.009),(.023,-.009,.013,.005)],sallow,12)

# The yellow jacket has an empty, deep hood. Nothing identifies its wearer.
for side in [-1,1]:
    x = .119*side
    sweep("Visitor",[(x,.005,.04,.061,.123),(x,.071,.042,.063,.122),
                     (x,.116,.001,.055,.066),(x,.27,.0,.069,.08),
                     (x,.59,0,.084,.087)],boot,24,True)
sweep("Visitor",[(0,.353,0,.337,.196),(0,.387,0,.341,.196),
                 (0,.61,0,.301,.181),(0,.86,-.016,.285,.165),(0,1.03,-.022,.28,.17),
                 (0,1.25,0,.271,.169),(0,1.373,.0,.263,.155),(0,1.449,.0,.219,.132),
                 (0,1.497,0,.114,.122)],coat,72,True,.045)
tube("Visitor",[(0,.36,.20,.004),(0,.72,.187,.004),(0,1.013,.158,.004),
                (0,1.291,.179,.005),(0,1.472,.139,.005)],weld)
# Hood curves forward at the crown. The edge follows the opening, not the face.
sweep("Visitor",[(0,1.39,-.022,.16,.122),(0,1.477,-.025,.165,.132),
                 (0,1.61,-.026,.149,.144),(0,1.717,.015,.14,.16),
                 (0,1.783,.011,.108,.117),(0,1.806,.014,.039,.043)],coat,56,True,.024)
sweep("Visitor",[(0,1.453,.15,.05,.025),(0,1.513,.142,.117,.054),
                 (0,1.636,.153,.124,.071),(0,1.722,.172,.119,.038),
                 (0,1.743,.185,.084,.018)],black,44,True)
rim=[(-.01,1.443,.172,.012),(-.108,1.491,.184,.014),(-.138,1.625,.218,.013),
     (-.124,1.72,.239,.011),(-.072,1.758,.245,.013),(.024,1.769,.238,.011),
     (.121,1.73,.229,.014),(.139,1.633,.209,.013),(.111,1.492,.172,.012),(.01,1.443,.172,.012)]
tube("Visitor",rim,gold,16)
for side in (-1,1):
    tube("Visitor",[(side*.092,1.487,.167,.004),(side*.065,1.365,.18,.004),
                    (side*.079,1.27,.176,.003)],grime,10)
tube("Visitor",[(-.179,1.366,0,.102),(-.254,1.304,.013,.093),(-.283,1.1,.026,.08),
                (-.308,.986,.037,.07),(-.333,.763,.033,.061)],coat,22)
tube("Visitor",[(.184,1.366,0,.11),(.269,1.316,.08,.091),(.274,1.136,.211,.096),
                (.267,1.083,.261,.08),(.207,1.169,.357,.085),(.18,1.274,.421,.075),
                (.164,1.382,.463,.056)],coat,28)
tube("Visitor",[(.171,1.342,.455,.061),(.164,1.367,.462,.059)],weld,24)

for name, pieces in groups.items():
    bpy.ops.object.select_all(action="DESELECT")
    for ob in pieces:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = pieces[0]
    bpy.ops.object.join()
    pieces[0].name = name
hand=groups["TaiReach"][0]
hand.shape_key_add(name="Basis")
for pose in ["TaiHalf","TaiGrip"]:
    target = groups[pose][0]
    key = hand.shape_key_add(name=pose, from_mix=False)
    assert len(target.data.vertices)==len(key.data)
    for v,vert in zip(key.data,target.data.vertices):
        v.co=vert.co
    if pose=="TaiHalf":
        bpy.data.objects.remove(target,do_unlink=True)
bpy.ops.export_scene.gltf(filepath=str(out), export_format="GLB", export_animations=False,
                          export_cameras=False, export_normals=True, export_texcoords=False)
print("Carbon",out.stat().st_size)
