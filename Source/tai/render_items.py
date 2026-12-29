"""Render 5 high-craft 256x256 transparent PNG item icons in Blender 5.1 for Inventory UI."""
import bpy, math, random
from pathlib import Path
from mathutils import Vector
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'Photorealistic/Game/UI/Items'
REF = ROOT / 'Rebuilt/TaiRef'
OUT.mkdir(parents=True, exist_ok=True)

def mat(name, hex_col, rough=0.45, metal=0.0, emit=0.0, alpha=1.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes['Principled BSDF']
    rgb = [((int(hex_col[i:i+2], 16) / 255.0) ** 2.2) for i in (0, 2, 4)]
    bsdf.inputs['Base Color'].default_value = (*rgb, 1.0)
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Metallic'].default_value = metal
    if alpha < 1.0:
        bsdf.inputs['Alpha'].default_value = alpha
    if emit > 0:
        bsdf.inputs['Emission Color'].default_value = (*rgb, 1.0)
        bsdf.inputs['Emission Strength'].default_value = emit
    return m

def clear_objects(keep):
    for ob in list(bpy.data.objects):
        if ob not in keep:
            bpy.data.objects.remove(ob, do_unlink=True)

def add_cyl(name, r1, r2, depth, loc, rot, material, segs=32):
    bpy.ops.mesh.primitive_cone_add(vertices=segs, radius1=r1, radius2=r2, depth=depth, location=loc, rotation=rot)
    ob = bpy.context.active_object
    ob.name = name
    ob.data.materials.append(material)
    bpy.ops.object.shade_smooth()
    return ob

def add_box(name, size, loc, rot, material, bevel=0.004):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    ob = bpy.context.active_object
    ob.name = name
    ob.scale = size
    bpy.ops.object.transform_apply(scale=True)
    if bevel > 0:
        mod = ob.modifiers.new('Bevel', 'BEVEL')
        mod.width = bevel
        mod.segments = 3
    ob.data.materials.append(material)
    bpy.ops.object.shade_smooth()
    return ob

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE'
scene.render.resolution_x = 256
scene.render.resolution_y = 256
scene.render.film_transparent = True
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGBA'

world = bpy.data.worlds.new('Studio')
world.use_nodes = True
bg = world.node_tree.nodes['Background']
bg.inputs['Color'].default_value = (0.04, 0.07, 0.08, 1.0)
bg.inputs['Strength'].default_value = 0.75
scene.world = world

cam_data = bpy.data.cameras.new('IconCam')
cam_data.lens = 65
cam = bpy.data.objects.new('IconCam', cam_data)
scene.collection.objects.link(cam)
scene.camera = cam

def add_lamp(name, kind, energy, color, loc):
    ld = bpy.data.lights.new(name, kind)
    ld.energy = energy
    ld.color = color
    if kind == 'AREA':
        ld.size = 1.2
    ob = bpy.data.objects.new(name, ld)
    scene.collection.objects.link(ob)
    ob.location = loc
    ob.rotation_euler = (-Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    return ob

key_l = add_lamp('Key', 'AREA', 45.0, (1.0, 0.95, 0.88), (1.3, -1.4, 1.5))
rim_l = add_lamp('Rim', 'AREA', 38.0, (0.55, 0.95, 0.88), (-1.4, 1.2, 1.1))
fill_l = add_lamp('Fill', 'POINT', 12.0, (0.7, 0.82, 1.0), (0.2, -1.8, -0.6))
KEEP = {cam, key_l, rim_l, fill_l}

M_RUBBER = mat('Rubber', '1c2225', 0.48, 0.25)
M_METAL = mat('Metal', '525b5e', 0.24, 0.85)
M_CHROME = mat('Chrome', 'b8c6d1', 0.16, 0.95)
M_BRASS = mat('Brass', 'c89d5c', 0.25, 0.88)
M_LENS = mat('Lens', 'ffe2a8', 0.1, 0.0, emit=3.8)
M_COAT = mat('Coat', 'e9a12c', 0.56, 0.05)
M_PEN_BODY = mat('PenBody', '2c6eb8', 0.22, 0.1)
M_BLOOD = mat('Blood', '7c120d', 0.28, 0.05)
M_RED = mat('Red', 'c9301e', 0.34, 0.18)
M_PHONE = mat('Phone', '12191c', 0.28, 0.65)
M_SCREEN = mat('Screen', '081214', 0.14, 0.1)
M_CRACK = mat('Crack', '8fb3ad', 0.2, 0.0, emit=1.6)
M_DIGIT = mat('Digit', '68b5a2', 0.2, 0.0, emit=3.2)

def aim_cam(pos, target=(0, 0, 0), lens=65):
    cam.location = pos
    cam.data.lens = lens
    cam.rotation_euler = (Vector(target) - Vector(pos)).to_track_quat('-Z', 'Y').to_euler()

def render_icon(filename):
    scene.render.filepath = str(OUT / filename)
    bpy.ops.render.render(write_still=True)
    print('Rendered', filename)

# 1. Torch (Flashlight)
clear_objects(KEEP)
rot = (math.radians(62), math.radians(12), math.radians(-38))
root = bpy.data.objects.new('Root', None)
scene.collection.objects.link(root)
root.rotation_euler = rot
for p in [
    add_cyl('body', 0.042, 0.042, 0.26, (0, 0, -0.05), (0, 0, 0), M_RUBBER),
    add_cyl('neck', 0.045, 0.074, 0.08, (0, 0, 0.11), (0, 0, 0), M_METAL),
    add_cyl('head', 0.076, 0.076, 0.055, (0, 0, 0.175), (0, 0, 0), M_RUBBER),
    add_cyl('brass', 0.078, 0.078, 0.012, (0, 0, 0.155), (0, 0, 0), M_BRASS),
    add_cyl('lens', 0.068, 0.068, 0.008, (0, 0, 0.201), (0, 0, 0), M_LENS),
    add_cyl('cap', 0.044, 0.044, 0.018, (0, 0, -0.182), (0, 0, 0), M_METAL),
]:
    p.parent = root
for i in range(7):
    ring = add_cyl(f'grip_{i}', 0.0445, 0.0445, 0.008, (0, 0, -0.12 + i * 0.022), (0, 0, 0), M_METAL)
    ring.parent = root
aim_cam((0.0, -0.84, 0.14), (-0.01, 0, 0.03), 66)
render_icon('torch.png')

# 2. Coat (Raincoat from simulated cloth npz)
clear_objects(KEEP)
npz = np.load(REF / 'coat.npz')
pts = npz['p']
ix = npz['ix'].reshape(-1, 3)
mesh = bpy.data.meshes.new('CoatMesh')
center = (pts.max(axis=0) + pts.min(axis=0)) * 0.5
verts = [(float(p[0] - center[0]), float(-(p[2] - center[2])), float(p[1] - center[1])) for p in pts]
mesh.from_pydata(verts, [], [tuple(int(k) for k in tri) for tri in ix])
mesh.update()
coat_ob = bpy.data.objects.new('Coat', mesh)
coat_ob.data.materials.append(M_COAT)
scene.collection.objects.link(coat_ob)
bpy.context.view_layer.objects.active = coat_ob
coat_ob.select_set(True)
bpy.ops.object.shade_smooth()
coat_ob.rotation_euler = (0, 0, math.radians(22))
span = float((pts.max(axis=0) - pts.min(axis=0)).max())
aim_cam((0.0, -span * 1.95, span * 0.06), (0, 0, 0.0), 64)
render_icon('coat.png')

# 3. Pen (Bloody ballpoint pen)
clear_objects(KEEP)
root = bpy.data.objects.new('PenRoot', None)
scene.collection.objects.link(root)
root.rotation_euler = (math.radians(58), math.radians(-10), math.radians(42))
for p in [
    add_cyl('barrel', 0.011, 0.011, 0.24, (0, 0, -0.02), (0, 0, 0), M_PEN_BODY),
    add_cyl('grip', 0.012, 0.0115, 0.065, (0, 0, 0.08), (0, 0, 0), M_RUBBER),
    add_cyl('cone', 0.011, 0.0025, 0.036, (0, 0, 0.128), (0, 0, 0), M_CHROME),
    add_cyl('tip_blood', 0.0055, 0.0015, 0.028, (0, 0, 0.138), (0, 0, 0), M_BLOOD),
    add_cyl('stain1', 0.0126, 0.0122, 0.038, (0, 0, 0.095), (0, 0, 0), M_BLOOD),
    add_box('clip', (0.005, 0.016, 0.075), (0, -0.014, -0.085), (0, 0, 0), M_CHROME, 0.001),
    add_cyl('clicker', 0.007, 0.007, 0.025, (0, 0, -0.148), (0, 0, 0), M_CHROME),
]:
    p.parent = root
aim_cam((0.0, -0.56, 0.08), (0, 0, 0.0), 72)
render_icon('pen.png')

# 4. Broken Phone (Cracked 02:15 phone)
clear_objects(KEEP)
root = bpy.data.objects.new('PhoneRoot', None)
scene.collection.objects.link(root)
root.rotation_euler = (math.radians(28), math.radians(-16), math.radians(-18))
add_box('chassis', (0.148, 0.016, 0.288), (0, 0, 0), (0, 0, 0), M_PHONE, 0.010).parent = root
add_box('glass', (0.134, 0.004, 0.270), (0, -0.008, 0), (0, 0, 0), M_SCREEN, 0.002).parent = root
add_box('notch', (0.042, 0.003, 0.009), (0, -0.0105, 0.121), (0, 0, 0), M_RUBBER, 0.002).parent = root
font_path = ROOT / 'Photorealistic/Game/Typography/BeVietnamPro-Bold.ttf'
fnt = bpy.data.fonts.load(str(font_path))
cu = bpy.data.curves.new('TimeTxt', 'FONT')
cu.body = '02:15'
cu.font = fnt
cu.size = 0.040
cu.align_x = 'CENTER'
cu.align_y = 'CENTER'
cu.materials.append(M_DIGIT)
tob = bpy.data.objects.new('TimeOb', cu)
scene.collection.objects.link(tob)
tob.parent = root
tob.location = (0, -0.0112, 0.012)
tob.rotation_euler = (math.radians(90), 0, 0)
rng = random.Random(215)
for sx, sz in [(-0.032, 0.068), (0.034, -0.058)]:
    for k in range(9):
        ang = k * (math.tau / 9.0) + rng.uniform(-0.18, 0.18)
        ex = max(-0.061, min(0.061, sx + math.cos(ang) * rng.uniform(0.045, 0.11)))
        ez = max(-0.126, min(0.126, sz + math.sin(ang) * rng.uniform(0.045, 0.12)))
        dx, dz = ex - sx, ez - sz
        ln = math.hypot(dx, dz)
        if ln < 0.01:
            continue
        cr = add_box(f'cr_{sx}_{k}', (0.0016, 0.0015, ln), ((sx + ex) * 0.5, -0.0108, (sz + ez) * 0.5), (0, -math.atan2(dz, dx) + math.pi / 2, 0), M_CRACK, 0)
        cr.parent = root
aim_cam((0.0, -0.68, 0.06), (0, 0, 0), 68)
render_icon('broken.png')

# 5. Emergency Hammer
clear_objects(KEEP)
root = bpy.data.objects.new('HammerRoot', None)
scene.collection.objects.link(root)
root.rotation_euler = (math.radians(38), math.radians(14), math.radians(-34))
add_cyl('shaft', 0.019, 0.015, 0.30, (0, 0, -0.03), (0, 0, 0), M_RED).parent = root
for i in range(6):
    add_cyl(f'hg_{i}', 0.0215, 0.0215, 0.014, (0, 0, -0.145 + i * 0.022), (0, 0, 0), M_RUBBER).parent = root
add_cyl('collar', 0.020, 0.023, 0.032, (0, 0, 0.095), (0, 0, 0), M_CHROME).parent = root
add_cyl('cross', 0.024, 0.024, 0.165, (0, 0, 0.125), (0, math.pi / 2, 0), M_RED).parent = root
for side in (-1, 1):
    r1, r2 = (0.022, 0.002) if side > 0 else (0.002, 0.022)
    add_cyl(f'tip_{side}', r1, r2, 0.056, (side * 0.108, 0, 0.125), (0, math.pi / 2, 0), M_CHROME).parent = root
aim_cam((0.0, -0.76, 0.06), (0, 0, -0.01), 66)
render_icon('hammer.png')
