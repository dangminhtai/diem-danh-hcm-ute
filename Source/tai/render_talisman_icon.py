"""Render 256x256 transparent PNG icon for yellow paper talismans (seal.png) matching render_items.py."""
import bpy, math
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'Photorealistic/Game/UI/Items'
OUT.mkdir(parents=True, exist_ok=True)

def mat(name, hex_col, rough=0.52, metal=0.0, emit=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes['Principled BSDF']
    rgb = [((int(hex_col[i:i+2], 16) / 255.0) ** 2.2) for i in (0, 2, 4)]
    bsdf.inputs['Base Color'].default_value = (*rgb, 1.0)
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Metallic'].default_value = metal
    if emit > 0:
        bsdf.inputs['Emission Color'].default_value = (*rgb, 1.0)
        bsdf.inputs['Emission Strength'].default_value = emit
    return m

def add_box(name, size, loc, rot, material, bevel=0.002):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    ob = bpy.context.active_object
    ob.name = name
    ob.scale = size
    bpy.ops.object.transform_apply(scale=True)
    if bevel > 0:
        mod = ob.modifiers.new('Bevel', 'BEVEL')
        mod.width = bevel
        mod.segments = 2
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
cam_data.lens = 66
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

add_lamp('Key', 'AREA', 42.0, (1.0, 0.94, 0.84), (1.3, -1.4, 1.4))
add_lamp('Rim', 'AREA', 34.0, (0.55, 0.95, 0.88), (-1.4, 1.2, 1.1))
add_lamp('Fill', 'POINT', 12.0, (0.7, 0.82, 1.0), (0.2, -1.8, -0.6))

M_PAPER = mat('YellowPaper', 'dfb14b', 0.68, 0.0)
M_PAPER2 = mat('YellowPaperBack', 'c89a39', 0.72, 0.0)
M_CINNABAR = mat('Cinnabar', 'a81d15', 0.50, 0.0, emit=0.25)

root = bpy.data.objects.new('SealRoot', None)
scene.collection.objects.link(root)
root.rotation_euler = (math.radians(16), math.radians(-12), math.radians(-18))

# Fanned stack of yellow paper talismans with cinnabar brush strokes
for idx, (ang, dx, dy, mat_p) in enumerate([(-0.14, -0.024, 0.012, M_PAPER2), (0.09, 0.018, 0.006, M_PAPER2), (0.0, 0.0, 0.0, M_PAPER)]):
    sheet = add_box(f'sheet_{idx}', (0.108, 0.0035, 0.295), (dx, dy, 0), (0, ang, 0), mat_p, 0.0012)
    sheet.parent = root

# Cinnabar red border & glyph strokes on top sheet
for bx, bz, bw, bh, rot_y in [
    (0.0, -0.0022, 0.088, 0.004, 0.0),
    (0.0, -0.0022, 0.005, 0.225, 0.0),
    (0.0, -0.0022, 0.068, 0.005, 0.35),
    (0.0, -0.0022, 0.068, 0.005, -0.35),
    (-0.018, -0.0022, 0.044, 0.005, 0.62),
    (0.018, -0.0022, 0.044, 0.005, -0.62),
]:
    st = add_box('stroke', (bw, 0.0015, bh), (bx, -0.0022, bz), (0, rot_y, 0), M_CINNABAR, 0.0005)
    st.parent = root

for k, zz in enumerate([0.112, 0.072, 0.028, -0.024, -0.072, -0.108]):
    bar = add_box(f'bar_{k}', (0.058 if k % 2 == 0 else 0.042, 0.0015, 0.007), (0, -0.0023, zz), (0, 0.08 * ((k % 3) - 1), 0), M_CINNABAR, 0.0005)
    bar.parent = root

cam.location = (0.0, -0.72, 0.04)
cam.rotation_euler = (Vector((0, 0, 0)) - Vector(cam.location)).to_track_quat('-Z', 'Y').to_euler()
scene.render.filepath = str(OUT / 'seal.png')
bpy.ops.render.render(write_still=True)
print('Rendered seal.png')
