"""Field recording crew, scooter and portable PA for the F1 walk.
blender -b -t 4 -P Photorealistic/Tools/relay_cast.py
Parts are local to their own pivots in metres, facing Godot +Z.
"""
from math import sin, cos, pi, tau, exp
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


def loft(rows, mat, n=24, folds=True):
    pts=[]
    faces=[]
    for k,(y,rx,rz,z) in enumerate(rows):
        for i in range(n):
            t=tau*i/n
            ripple=1+.026*cos(t*9+k*.23)+.012*sin(t*5-k*.53) if folds else 1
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
    return ob


def sculpt_face():
    # A single continuous skin surface. The sockets, cheekbones and nose
    # share normals with the rest of the face, even at very close range.
    profile = [(-.007,.015,.014,.06),(.002,.038,.041,.06),(.018,.055,.058,.045),
               (.038,.071,.077,.03),(.07,.081,.093,.015),(.1,.087,.102,.006),
               (.115,.088,.105,.002),(.14,.09,.108,.001),(.18,.09,.102,-.002),
               (.217,.074,.082,-.004),(.24,.031,.039,0),(.244,.002,.003,0)]
    def bump(x,y,px,py,wx,wy):
        return exp(-((x-px)/wx)**2-((y-py)/wy)**2)
    points,faces=[],[]
    n=112
    for i in range(103):
        y=-.007+.251*i/102
        lower,upper=next((a,b) for a,b in zip(profile,profile[1:]) if y<=b[0]+1e-6)
        f=(y-lower[0])/(upper[0]-lower[0])
        rx,rz,z0=[lower[k]*(1-f)+upper[k]*f for k in (1,2,3)]
        for j in range(n):
            a=j*tau/n
            x=rx*sin(a)
            u=abs(x)
            z=z0+rz*cos(a)
            if cos(a)>0:
                z+=.007*bump(u,y,.048,.086,.026,.022)
                z-=.006*bump(u,y,.035,.114,.023,.009)
                z+=.005*bump(u,y,.035,.132,.024,.011)
                z+=.015*bump(u,y,0,.101,.009,.031)+.016*bump(u,y,0,.079,.012,.010)
                z+=.009*bump(u,y,.012,.075,.008,.007)
                z+=.004*bump(u,y,0,.045,.026,.01)+.004*bump(u,y,0,.012,.027,.012)
            points.append(xyz((x,y,z)))
            if i:
                k=(i-1)*n+j
                l=(i-1)*n+(j+1)%n
                faces.append((k,l,l+n,k+n))
    data=bpy.data.meshes.new('Facial planes')
    data.from_pydata(points,[],faces)
    data.update()
    obj=bpy.data.objects.new('Skin',data)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj
    add(skin)
    shade=paint('nhan_warm','8f5646')
    shadow=paint('nhan_crease','643b30')
    for side in [-1,1]:
        oval((side*.009,.073,.121),(.0038,.0018,.0024),shadow)
        for j in range(8):
            line([(side*.014,.134+j*.00044,.112),(side*.036,.132+j*.00060,.105),
                  (side*.05,.13+j*.0004,.095),(side*.063,.125+j*.0002,.080)],.00062,hair)
        # A tired lower lid and a shallow fold in the upper lid.
        for sign in [-1,1]:
            coords=[]
            for j in range(13):
                t=j/12
                coords.append((side*(.018+.033*t),.111+.002*t+sign*.005*sin(pi*t),
                               .106-.017*t+.004*sin(pi*t)))
            line(coords,.00155,shade if sign<0 else shadow)
        line([(side*.021,.119,.104),(side*.034,.121,.103),(side*.05,.119,.091)],.0008,shade)
    for i in range(-8,9):
        u=i/8
        x=u*.024
        z=.112-.005*u*u
        y=.044+.002*u*u-.001*u
        oval((x,y+.0015+.0013*sin(abs(u)*pi*2),z),(.004,.0029-.0017*abs(u),.0028),flesh)
        oval((x,y-.002,z),(.004,.0032-.002*abs(u),.0028),shade)
        oval((x,y,z+.002),(.003,.0009,.001),shadow)
    oval((-.043,.061,.097),(.0017,.0019,.0016),shadow)

def hair_lock(points, widths, mat):
    # Tapered locks following the skull, with a flattened cross section.
    verts,faces=[],[]
    for j,p in enumerate(points):
        tangent=(xyz(points[min(j+1,len(points)-1)])-xyz(points[max(j-1,0)])).normalized()
        normal=(xyz(p)-xyz((0,.132,0))).normalized()
        across=tangent.cross(normal).normalized()
        up=across.cross(tangent)
        for i in range(8):
            t=tau*i/8
            verts.append(xyz(p)+widths[j]*(cos(t)*across+.56*sin(t)*up))
            if j:
                a,b=(j-1)*8+i,(j-1)*8+(i+1)%8
                faces.append([a,b,b+8,a+8])
    mesh=bpy.data.meshes.new('wet fringe')
    mesh.from_pydata(verts,[],faces)
    ob=bpy.data.objects.new('lock',mesh)
    bpy.context.collection.objects.link(ob)
    bpy.context.view_layer.objects.active=ob
    add(mat)


def collar_leaf(side, mat):
    # Two pressed folds, following the slope from the neck to the shoulder.
    verts = [(side*x,y,z) for x,y,z in [
        (.012,.546,.095),(.051,.577,.073),(.091,.571,.008),
        (.137,.514,.056),(.076,.455,.127),(.060,.524,.112)]]
    mesh=bpy.data.meshes.new('collar')
    mesh.from_pydata([xyz(p) for p in verts],[],[(0,1,5),(1,2,5),(2,3,5),(3,4,5),(4,0,5)])
    ob=bpy.data.objects.new('lapel',mesh)
    bpy.context.collection.objects.link(ob)
    bpy.context.view_layer.objects.active=ob
    add(mat,False)
    solid=ob.modifiers.new('fold','SOLIDIFY')
    solid.thickness=.004
    bpy.ops.object.modifier_apply(modifier=solid.name)
    line(verts[3:5]+[verts[0]],.0025,mat)


rubber=paint('rubber','141719',.76)
coal=paint('binder','25292e')
steel=paint('iron','878582',.31,.65)
chrome=paint('bracket','c4c8bf',.22,.8)
denim=paint('pants','172435')
polo=paint('HCMUTE_Polo','ffffff',.81)
print_map=polo.node_tree.nodes.new('ShaderNodeTexImage')
print_map.image=bpy.data.images.load(str(Path(__file__).with_name('nhan_polo.png')))
polo.node_tree.links.new(print_map.outputs['Color'],polo.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
rib=paint('polo_rib','153ea7',.77)
cotton=paint('polo_sleeve','ced6df',.83)
button=paint('polo_button','0b2666',.38)
band=paint('reflective','f5e9b2',.35)
rain=paint('ocher','d69c21',.4)
skin=paint('nhan_skin','bb8568',.61)
red=paint('redink','aa2220')
white=paint('linen','d8d9ca')
lens=paint('visor','0a1316',.18)
amber=paint('signal','ef8729',.33)
shell=paint('bluecoat','1f5764',.32,.33)
ox=paint('bordeaux','792932',.28,.37)
hair=paint('nhan_hair','181514',.46)
wet=paint('nhan_fringe','241d1a',.35)
flesh=paint('lips','864537')

# Torso origin at hips. Knees, shoulders, ankles and neck have separate pivots.
group='Polo'
shirt=loft([(-.064,.204,.138,0),(-.053,.207,.14,0),(.015,.198,.143,0),
              (.04,.191,.132,0),(.065,.17,.117,0),(.138,.162,.12,.0),
              (.22,.178,.126,.005),(.30,.191,.135,.008),(.405,.211,.137,.006),
              (.489,.219,.124,0),(.524,.184,.105,0),(.552,.11,.084,0),
              (.562,.067,.064,0)],polo,48)
# Split at side seams. The two halves of the atlas are viewed from opposite sides.
mesh=shirt.data
for face in mesh.polygons:
    front=face.center.y<0
    for index in face.loop_indices:
        x,_,height=mesh.vertices[mesh.loops[index].vertex_index].co
        u=.25+x/1.04 if front else .75-x/1.04
        mesh.uv_layers.active.data[index].uv=(u,1-(.625-height)*1.5/1.04)
rod((0,.49,0),(0,.66,0),.07,skin,.062)
loft([(.535,.104,.09,0),(.567,.09,.088,0),(.588,.076,.078,0)],rib,32)
for side in [-1,1]:
    collar_leaf(side,rib)
line([(0,.303,.149),(0,.41,.149),(0,.487,.129),(0,.55,.09)],.013,rib)
for y,z in [(.338,.164),(.406,.164),(.473,.148)]:
    oval((0,y,z),(.009,.009,.005),button)
group='CrewHead'
sculpt_face()
oval((0,.12,-.052),(.098,.115,.077),hair,28)
oval((0,.187,-.008),(.105,.077,.121),hair,32)
for s in [-1,1]:
    oval((s*.093,.093,0),(.015,.031,.019),skin)
    oval((s*.101,.095,.011),(.006,.017,.007),flesh)
    oval((s*.034,.112,.096),(.017,.0057,.0068),white,24).rotation_euler.z=s*.45
    oval((s*.034,.112,.102),(.0055,.0054,.0027),lens,20).rotation_euler.z=s*.41
    oval((s*.034-.0017,.114,.105),(.001,.0009,.0008),white)
    hair_lock([(s*.065,.216,.036),(s*.092,.173,.034),(s*.093,.132,.031),
               (s*.092,.085,.032)],[.032,.028,.018,.001],hair)
for j in range(-7,8):
    u=j/7
    x=u*.089
    h=.017*abs(u)+.006*sin(j*4)
    hair_lock([(x*.61-.019,.228,-.049),(x*.74-.016,.256-h,-.003),
               (x*.86-.003,.238-h,.061),(x,.195-h,.106-.045*u*u),
               (x+.014,.155-h+.013*cos(3*j),.114-.056*u*u)],
              [.016,.021,.023,.016,.0004],wet if j%3==1 else hair)
group='LidSkin'
oval((0,0,0),(.017,.0068,.003),skin,24)
group='Bruise'
line([(.017,.044,.111),(.022,.04,.109),(.025,.032,.106),(.023,.025,.103)],.0018,paint('bloodline','6e1714',.26))
oval((.023,.025,.103),(.0024,.004,.0027),red)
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
    if ghost:
        rod((0,0,0),(0,-.299,0),.081,rain,.057)
        rod((0,-.197,0),(0,-.218,0),.069,band)
    else:
        loft([(-.19,.074,.074,0),(-.158,.078,.077,0),(-.128,.076,.076,0),
                (-.04,.077,.079,0),(.01,.073,.077,0),(.045,.062,.069,0),
                (.069,.04,.048,0),(.074,.002,.002,0)],cotton,28)
        rod((0,-.185,0),(0,-.217,0),.075,rib,.071,24)
        rod((0,-.21,0),(0,-.299,0),.062,skin,.057)
    if ghost:oval((0,0,0),(.08,.069,.083),rain)
    group='RainHand' if ghost else 'Hand'
    mat=coal if ghost else skin
    loft([(-.266,.034,.029,0),(-.232,.033,.029,0),(-.19,.037,.038,-.003),
          (-.09,.053,.05,-.004),(-.048,.056,.056,0),(.011,.051,.051,0),
          (.033,.029,.025,0)],rain if ghost else skin,24,False)
    oval((0,-.291,.005),(.043,.062,.028),mat)
    for j in range(4):
        x=(j-1.5)*.019
        y=-.323+.005*abs(j-2)
        joint=(x*.96,y-.032,.01)
        end=(x*.88,y-.059+.005*abs(j-2),.032)
        rod((x,y,.004),joint,.0104,mat,.009)
        oval(joint,(.0098,.011,.01),mat)
        rod(joint,end,.0094,mat,.0077)
        oval(end,(.0077,.008,.008),mat)
    line([(.029,-.272,.012),(.046,-.302,.031),(.035,-.322,.045)],.011,mat)
group='Coat'
loft([(-.32,.27,.19,0),(-.12,.222,.16,0),(.21,.185,.145,0),(.45,.237,.158,0),(.55,.154,.12,0)],rain)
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

# Chapter four. Everything stands on the same grey flight trolley.
enamel=paint("ForestEnamel","254643",.36,.18)
bakelite=paint("Bakelite","26241f",.28)
baketrim=paint("BakeliteTrim","564538",.51)
brass=paint("KeyBrass","c29652",.3,.65)
twine=paint("CottonTie","981c14")
group='DormTag'
tyre((0,0,0),.027,.0038,steel,(0,0,1))
tyre((-.012,-.045,0),.016,.0058,brass,(0,0,1))
box((-.012,-.085,0),(.015,.06,.006),brass,.001)
for i in range(4):
    box((-.006,-.112+i*.009,0),(.014+.009*(i%2),.006,.006),brass)
box((.06,-.042,.004),(.106,.044,.009),enamel,.005)
box((.06,-.042,.009),(.094,.032,.001),white)
for j in range(4):
    for i in range(3):
        rod((j*.005,.026-i*.005,0),(j*.005-.012,.018-i*.005,.013),.003,twine)
for j in [-1,1]:
    line([(0,.023,0),(.023*j,.06,0),(.029*j,.096,.01),(.011*j,.12,.019)],.0024,twine)
group='AvCart'
for y in [.16,.55,1.02]:
    box((0,y,0),(1.08,.043,.638),enamel,.016)
    for z in [-.295,.295]:
        box((0,y+.018,z),(1.08,.035,.024),steel,.004)
for x in [-.48,.48]:
    for z in [-.264,.264]:
        rod((x,.09,z),(x,1.04,z),.023,steel)
        tyre((x,.078,z),.055,.019,rubber)
        rod((x-.03,.078,z),(x+.03,.078,z),.037,steel)
    rod((x,1.04,-.26),(x,1.16,-.26),.025,steel)
rod((-.48,1.16,-.26),(.48,1.16,-.26),.026,rubber)
for j in range(3):
    box((-.18,.23+.1*j,-.01),(.51,.089,.406),coal,.01)
    box((-.17,.23+.1*j,.195),(.264,.048,.004),white)
for j in range(7):
    tyre((.202,.61+.039*j,0),.18,.021,rubber,(0,1,0))
box((-.261,.738,.003),(.36,.32,.414),baketrim,.012)
for j in range(5):box((-.26,.668+j*.028,.219),(.28,.013,.006),coal)
group='LineUnit'
box((0,.24,-.06),(.84,.478,.344),enamel,.031)
box((0,.235,.11),(.77,.393,.028),bakelite,.012)
for x in [-.357,.357]:
    for y in [.067,.406]:
        rod((x,y,.122),(x,y,.131),.012,steel)
        box((x,y,.132),(.017,.003,.002),coal)
for i in [-1,0,1]:
    x=i*.176+.048
    tyre((x,.18,.135),.04,.009,chrome,(0,0,1))
    rod((x,.18,.128),(x,.18,.166),.032,red if not i else steel)
    box((x,.288,.129),(.121,.052,.009),white)
    tyre((x,.358,.135),.023,.005,steel,(0,0,1))
    oval((x,.358,.138),(.02,.02,.009),amber)
for j in range(9):
    box((.041,.07+.007*j,.128),(.39,.003,.004),rubber)
for y in [.09,.369]:box((-.284,y,.164),(.128,.029,.096),steel,.009)
group='Receiver'
box((0,0,0),(.054,.295,.065),bakelite,.019)
for i in [-1,1]:
    y=.142*i
    rod((0,y,-.027),(0,y,.062),.043,bakelite,.058,28)
    tyre((0,y,.064),.054,.005,baketrim,(0,0,1))
    for j in range(8):
        x,z=.029*sin(tau*j/8),.029*cos(tau*j/8)
        rod((x,y+z,.061),(x,y+z,.066),.005,rubber)
group='ReviewDeck'
box((0,.333,-.04),(.86,.64,.486),baketrim,.031)
box((0,.35,.191),(.841,.571,.061),bakelite,.021)
box((-.055,.368,.219),(.653,.482,.041),rubber,.02)
box((-.055,.368,.238),(.595,.436,.019),lens,.009)
for j in range(2):
    y=.412+.112*j
    rod((.329,y,.219),(.329,y,.261),.044,coal,n=28)
    tyre((.329,y,.264),.037,.005,steel,(0,0,1))
    box((.329,y+.015,.267),(.006,.029,.004),band)
for i in range(17):box((.329,.12+i*.012,.224),(.109,.006,.01),rubber)
box((0,.042,0),(.896,.084,.49),coal,.009)
box((-.155,.042,.246),(.385,.028,.01),rubber)
for i in range(6):box((.086+i*.048,.042,.25),(.038,.022,.025),red if i==2 else steel)
for i in [-1,1]:
    for j in range(16):box((i*.43,.52,-.21+j*.021),(.006,.132,.009),rubber)
group='Spool'
for x in [-.114,.114]:
    rod((x-.012,0,0),(x+.012,0,0),.224,enamel,n=36)
    for j in range(6):
        a=tau*j/6
        rod((x-.016,.127*sin(a),.127*cos(a)),(x+.016,.127*sin(a),.127*cos(a)),.048,coal)
for i in range(12):tyre((-.095+i*.017,0,0),.172,.012,twine)
rod((-.17,0,0),(.17,0,0),.042,brass)
# The second door sits one narrow bay to the right of the real bathroom.
# The lock, chain and peephole must be clear even at arm's length.
group='NightDoor'
patina=paint('verdigris','324848',.71,.15)
rim=paint('frame_tin','565c55',.55,.43)
bronze=paint('handle_worn','ae884f',.26,.7)
chip=paint('door_wear','726653',.66)
box((0,.047,-.028),(.934,2.162,.065),patina,.009)
for side in [-1,1]:
    x=side*.48
    box((x,.05,-.021),(.051,2.198,.072),rim,.004)
    box((x,.05,.018),(.018,2.195,.018),coal,.003)
    for y in [-.88,-.39,.18,.77,1.034]:
        rod((x,y,.022),(x,y,.031),.007,steel)
box((0,1.148,-.014),(.999,.058,.078),rim,.004)
for y,h in [(.621,.786),(-.378,.911)]:
    box((0,y,.007),(.779,h,.021),rim,.009)
    box((0,y,.020),(.729,h-.043,.021),patina,.008)
    for j in [-1,1]:
        box((j*.334,y,.033),(.007,h-.108,.006),coal)
        box((0,y+j*(h-.105)*.5,.033),(.673,.006,.007),coal)
box((0,.864,.041),(.37,.124,.018),coal,.006)
box((0,.864,.052),(.35,.106,.008),enamel,.006)
for x in [-.158,.158]:rod((x,.864,.049),(x,.864,.062),.006,steel)
rod((0,.456,.026),(0,.456,.059),.035,bronze,n=32)
tyre((0,.456,.058),.026,.0056,chrome,(0,0,1))
oval((0,.456,.059),(.021,.021,.006),lens)
box((.392,.051,.03),(.109,.288,.026),rim,.009)
for y in [-.064,.167]:rod((.392,y,.041),(.392,y,.05),.006,steel)
rod((.392,0,.039),(.392,0,.061),.031,brass,n=30)
tyre((.392,0,.064),.021,.004,bronze,(0,0,1))
box((.392,0,.065),(.009,.03,.004),rubber)
rod((.392,.106,.045),(.392,.106,.113),.026,bronze,n=32)
rod((.244,.106,.113),(.398,.106,.113),.019,bronze,.023,22)
oval((.247,.106,.113),(.021,.019,.019),bronze)
for y in [-.828,.046,.863]:
    box((-.452,y,.019),(.089,.118,.017),rim,.003)
    rod((-.456,y-.069,.036),(-.456,y+.069,.036),.014,brass)
for j in range(26):
    x=.364+.034*sin(j*32.)
    y=.132+.182*sin(j*131.7)
    rod((x,y,.049),(x-.011*cos(j),y-.024,.048),.00077,chip,.00022,6)
for j in range(8):
    box((0,-.909+j*.019,.027),(.562,.009,.022),coal)
# Spare chain half still on the frame, too short to span the gap.
box((.442,.331,.03),(.074,.078,.034),brass,.004)
for j in range(11):
    tyre((.442-.0025*j,.343-.017*j,.068+.0015*j),.013,.0033,steel,(j%2,0,(j+1)%2))

group='StainedSlip'
box((0,0,0),(.168,.256,.0015),white)
for i in range(7):box((0,.041-.016*i,.001),(.136,.0008,.0006),rim)
for j in [0,1,2]:
    x=.041+.008*j
    oval((x,-.099+.009*j,.001),(.006,.009,.00058),red)
line([(.045,-.097,.001),(.043,-.106,.001),(.044,-.119,.001)],.0016,red)

# Wet slides under the dorm door. Broad bridge, grooves in the sole.
group='WetSlide'
sole=paint('wet_slide','462d28',.46)
oval((0,.017,0),(.062,.018,.135),sole,22)
for j in range(-5,6):
    span=.045+.007*cos(j)
    rod((-span,.027,.018*j),(span,.027,.018*j),.003,rubber)
for j in range(10):
    z=.02+j*.006
    pts=[(.055*cos(i*pi/14),.021+.047*sin(i*pi/14),z) for i in range(15)]
    line(pts,.0048,band if j in [2,3] else patina)

for name,objects in parts.items():
    bpy.ops.object.select_all(action='DESELECT')
    for ob in objects:ob.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    bpy.ops.object.join()
    ob=bpy.context.object
    ob.name=name
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_yup=True, export_animations=False)
