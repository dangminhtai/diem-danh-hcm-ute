"""A5-401 crystal. Run blender -b -P Source/tai/clock_glass.py [-- preview.jpg].

Build just the fracture, in the local frame of AfterHours/WallClock. The air
between chips stays clear. No overlapping transparent quads on the hands.
"""
from pathlib import Path
import sys

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
MODELS = ROOT / "Photorealistic/Game/Models"
sys.path.insert(0, str(ROOT / "Source"))
import kit

scene = kit.reset(samples=36, res=(840, 840))
scene.cycles.use_denoising = False
kit.collection("Crystal")
mesh = bpy.data.meshes.new("Crystal")
glass = kit.link(bpy.data.objects.new("Crystal", mesh))
kit.evidence(glass, "guessed", "Story detail • impact between 9 and 10 on the A5-401 clock")
for material in (
    kit.mat("Fissure", kit.srgb(32, 45, 47), .69, spec=.12),
    kit.mat("Bevel", kit.srgb(202, 231, 238), .18, .2,
            emit=kit.srgb(187, 225, 234), strength=.18),
    kit.mat("Flake", kit.srgb(107, 145, 149), .15, .52),
):
    mesh.materials.append(material)
vertices, faces, slots = [], [], []


def facet(points, material):
    # millimetres on the dial. Give the surfaces real depth for changing glints.
    start = len(vertices)
    vertices.extend((p.x / 1000, -d / 1000, p.y / 1000) for p, d in points)
    faces.append(tuple(range(start, len(vertices))))
    slots.append(material)


def split(points, width, depth):
    path = [Vector(p) for p in points]
    for i, p in enumerate(path):
        tangent = (path[min(i+1, len(path)-1)] - path[max(i-1, 0)]).normalized()
        side = Vector((-tangent.y, tangent.x))
        w = width * (1 - .88 * i / (len(path)-1))
        if i % 3 == 1:
            w *= .73
        row = [(p - side*w*.55, depth), (p + side*w*.06, depth - w*.38),
               (p + side*w*.46, depth + w*.18)]
        if i:
            for j in (0, 1):
                facet([prev[j], row[j], row[j+1], prev[j+1]], j)
        prev = row


# Avoid the pivot, both black hands, and the swept area of the jumping needle.
hit = (-233, 107)
for path in (
    [(-252,132), (-264,166), (-291,192), (-301,221), (-331,245)],
    [(-214,138), (-196,156), (-184,204), (-159,234), (-163,262), (-132,303), (-117,395)],
    [(-202,123), (-170,125), (-115,152), (-78,155), (-16,199), (32,205), (80,234)],
    [(-200,99), (-174,80), (-132,71), (-97,45), (-84,25), (-48,8)],
    [(-208,77), (-208,45), (-183,-11), (-185,-68), (-147,-163), (-152,-176), (-124,-236)],
    [(-241,76), (-272,32), (-279,-25), (-305,-72), (-310,-99), (-358,-156), (-367,-187)],
    [(-267,94), (-295,99), (-314,94), (-359,98), (-402,83)],
    [(-269,121), (-298,145), (-349,158), (-371,180)],
):
    split([hit, *path], 8.8, 71.3)

for path in (
    [(-269,121), (-252,132), (-214,138), (-202,123), (-200,99)],
    [(-267,94), (-254,76), (-241,76), (-208,77), (-200,99)],
    [(-264,166), (-239,180), (-196,156), (-170,125), (-174,80), (-208,45)],
    [(-272,32), (-305,54), (-314,94), (-298,145)],
    [(-291,192), (-262,246), (-265,285)],
    [(-159,234), (-121,254), (-88,317)],
    [(-115,152), (-64,123), (-45,129), (8,106)],
    [(-132,71), (-159,31), (-154,11)],
    [(-185,-68), (-233,-104), (-250,-145), (-298,-187)],
    [(-279,-25), (-339,-36), (-365,-30)],
):
    split(path, 3.9, 73.2)

# Individual flakes around a small missing chip. Keep a ragged silhouette.
ring = [(-204,114), (-215,119), (-221,130), (-234,118), (-246,127),
        (-248,115), (-264,110), (-251,102), (-255,92), (-241,94),
        (-234,77), (-226,96), (-215,88), (-217,104)]
for i, p in enumerate(ring):
    a, b = Vector(p), Vector(ring[i-1])
    v = Vector(hit)
    inner = v.lerp(a, .21 if i % 2 else .37)
    facet([(b, 73.5), (a, 73.5), (inner, 78 - i % 4)], (0, 2, 1, 0, 1)[i % 5])
    facet([(b, 73.5), (inner, 78 - i % 4), (v, 73.5)], 2 if i % 3 else 0)

assert all(x*x+z*z < .416**2 and -y > .067 for x, y, z in vertices)
mesh.from_pydata(vertices, [], faces)
for poly, slot in zip(mesh.polygons, slots):
    poly.material_index = slot
mesh.update()
glass.select_set(True)
bpy.context.view_layer.objects.active = glass
bpy.ops.export_scene.gltf(filepath=str(MODELS / "ClockGlass.glb"), use_selection=True,
                          export_format="GLB", export_extras=True, export_yup=True)


def preview(path):
    bpy.ops.import_scene.gltf(filepath=str(MODELS / "AfterHours.glb"))
    dial = bpy.data.objects["WallClock"]
    for obj in scene.objects:
        obj.hide_render = obj.name not in ("WallClock", "SecondHand", "Crystal")
    glass.matrix_world = dial.matrix_world.copy()
    centre = dial.matrix_world.translation
    kit.box("Wall", centre + Vector((-.16, 0, 0)), (.15, 4., 3.),
            kit.mat("Wall", kit.srgb(32, 44, 42), bump=.006, var=.28))
    for offset, power, tint in [((1.35, .75, 1.4), 43, (.62, .87, 1.)),
                                ((.84, -1.3, .06), 11, (1., .84, .64))]:
        bpy.ops.object.light_add(type='AREA', location=centre + Vector(offset))
        light = bpy.context.object
        light.rotation_euler = (-Vector(offset)).to_track_quat('-Z', 'Y').to_euler()
        light.data.energy, light.data.size, light.data.color = power, .82, tint
    bpy.ops.object.camera_add(location=centre + Vector((1.46, -.07, -.062)))
    scene.camera = camera = bpy.context.object
    camera.rotation_euler = (centre - camera.location).to_track_quat('-Z', 'Y').to_euler()
    camera.data.lens = 47.
    scene.render.image_settings.file_format = 'JPEG'
    scene.render.image_settings.quality = 94
    scene.render.filepath = str(Path(path).resolve())
    bpy.ops.render.render(write_still=True)


if "--" in sys.argv:
    preview(sys.argv[sys.argv.index("--")+1])
