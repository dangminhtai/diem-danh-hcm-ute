"""Design and export Tài's unbranded D1 handset with Blender 5.1 and blender-anything.

All dimensions in metres. The screen is a rounded, UV-mapped mesh shared by
the desk and inspection views. The game draws its Vietnamese text at runtime.
"""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Matrix

sys.path.insert(0, sys.argv[sys.argv.index("--") + 1])
import kit

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "Photorealistic/Game"
FRONT = Matrix.Rotation(math.pi/2, 3, "X")
BACK = Matrix.Rotation(-math.pi/2, 3, "X")
X = Matrix.Rotation(math.pi/2,3,"Z")
bpy.ops.wm.read_factory_settings(use_empty=True)
kit.collection("Handset")
basis = "Story • Tài's desk in D1-104, fictional phone shape and dimensions"


def material(name, rgb, rough=.4, metal=0):
    return kit.mat(name, kit.srgb(*rgb), rough=rough, metal=metal)


steel = material("Titanium", (124,144,146), .23, .78)
lip = material("Chamfer", (197,213,206), .18, .92)
graphite = material("Graphite", (24,34,39), .43, .33)
gasket = material("Gasket", (8,13,16), .72)
glass = material("Glass", (13,22,24), .085, .16)
dark = material("Speaker", (4,6,7), .63)
sapphire = material("Sapphire", (43,79,125), .11, .55)
amber = material("Amber liner", (236,143,64), .49, .24)
ceramic = material("Frost", (208,209,197), .41)
oled = material("OLED", (25,47,52), .25)


def contour(width, height, radius, depth):
    points = []
    for i,(a,b) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
        for j in range(13):
            theta = (i + j/12)*math.pi*.5
            points.append((a*(width*.5-radius)+radius*math.cos(theta), -depth,
                           b*(height*.5-radius)+radius*math.sin(theta)))
    return points


def layer(name, w, h, r, rear, front, mat, bevel=.0002, x=0., z=0.):
    levels = [(bevel,rear), (0.,rear+bevel), (0.,front-bevel), (bevel,front)]
    verts = []
    for inset, depth in levels:
        pts = contour(w-inset*2,h-inset*2,r-inset,depth)
        verts.extend([(i+x,j,k+z) for i,j,k in pts])
    n = len(pts)
    faces = [tuple(reversed(range(n)))]
    for ring in range(3):
        for i in range(n):
            a = ring*n+i
            b = ring*n+(i+1)%n
            faces.append((a,b,b+n,a+n))
    faces.append(tuple(range(n*3,n*4)))
    return kit.mesh(name, verts, faces, mat)


def lens(x, z, size, d, r, sign=1):
    orient = FRONT if sign>0 else BACK
    def ring(name, profile, mat):
        kit.lathe(name, profile, (x, -sign*d, z), mat, 32, orient)
    ring("Polished lens bezel", [(size,0),(size,r*.77),(size*.89,r),(size*.75,r)],steel)
    ring("Glass lens",[(size*.81,r*.99),(size*.78,r*1.04)],glass)
    ring("Iris",[(size*.56,r*1.04),(size*.51,r*1.09)],sapphire)
    ring("Pupil",[(size*.33,r*1.09),(size*.31,r*1.13)],dark)
    kit.lathe("Lens reflection",[(size*.09,0),(size*.08,.00004)],
              (x+size*.27,-sign*(d+r*1.13),z+size*.26),lip,12,orient)


layer("Brushed rail", .079,.158,.0118,-.0046,.0044,steel,.00074)
layer("Anodised back", .0778,.1569,.0111,-.005,-.0044,graphite)
layer("Gasket", .0784,.157,.0112,.004,.00468,gasket)
layer("Polished rim", .0776,.1566,.0109,.00462,.00496,lip,.00012)
layer("Cover glass", .0773,.1562,.0108,.00494,.00545,glass)
layer("Sensor bar",.019,.0044,.0022,.00546,.00585,dark,.00012,z=.0705)
lens(.0068,.0705,.00159,.00586,.00024)
layer("Earpiece",.0162,.00092,.00043,.00546,.00579,gasket,.00008,z=.07613)
for i in range(19):
    kit.box("Earpiece grill", ((i-9)*.00077,-.005815,.07613),(.00016,.000055,.00057),steel,bevel=0.)
for side,z0,h in [(-1,.038,.014),(-1,.021,.014),(1,.012,.019)]:
    kit.box("Button seat",(side*.03923,-.00014,z0),(.0015,.00478,h+.001),dark,bevel=.00047)
    kit.box("Key",(side*.03979,-.00014,z0),(.00152,.00385,h),lip,bevel=.00054)
    if side>0:
        kit.box("Power inlay",(.04056,-.0001,z0),(.00006,.00116,.0118),amber,bevel=0.)
for side in [-1,1]:
    for z in [-.053,.054]:
        kit.box("Antenna break",(side*.03932,.0,z),(.0004,.0078,.00132),graphite,bevel=.00012)
    for index in range(6):
        kit.lathe("Speaker bore",[(.00073,0),(.00073,.0002)],(side*(.011+.0023*index),.0,-.07911),dark,12)
kit.box("USB socket",(0.,0.,-.07902),(.0109,.00331,.00032),dark,bevel=.00012)
kit.box("USB tab",(0.,0.,-.07918),(.0072,.00075,.00022),steel,bevel=.00008)
layer("Camera island",.034,.036,.007,-.0064,-.00492,graphite,.00047,x=.018,z=.056)
for px,pz in [(.0108,.064),(.0251,.049)]:
    lens(px,pz,.0071,.0064,.00117,-1)
kit.lathe("Flash",[(.0031,0),(.003,.00028)],(.026,.00643,.064),ceramic,20,BACK)
# Merge small hardware surfaces only, leaving the glass display addressable.
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active=bpy.data.objects["Brushed rail"]
bpy.ops.object.convert(target="MESH")
bpy.ops.object.join()
body=bpy.context.object
body.name=body.data.name="PhoneBody"
kit.evidence(body,"guessed",basis)
width,height=.073,.152
verts=contour(width,height,.00888,.00549)
uvs=[(x/width+.5,z/height+.5) for x,y,z in verts]
display=kit.mesh("Display",verts,[tuple(range(len(verts)))],oled,uvs)
kit.evidence(display,"guessed",basis)
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=str(ART/"Models/D104Phone.glb"), export_format="GLB",
    use_selection=True, export_yup=True, export_animations=False, export_extras=True)
# Show a useful inspection view when opening the editable file.
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=="VIEW_3D":
            view=area.spaces.active
            view.clip_start=.001
            view.region_3d.view_distance=.258
            view.region_3d.view_rotation=FRONT.to_quaternion()
            view.shading.color_type="MATERIAL"
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"Source/tai/D104Phone.blend"),compress=True)
