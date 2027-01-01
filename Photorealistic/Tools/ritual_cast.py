"""Rebuild the lantern bearer, 39 students, and the veiled female student ghost:
blender -b -t 4 -P Photorealistic/Tools/ritual_cast.py

Blender -Y becomes local +Z in Godot. All dimensions are in metres.
Every lofted surface carries clean UVs so Godot's finishes.gd PBR Surface shader
applies real fabric, skin, leather and metal normal/roughness maps consistently
with Chapter 1.
"""
import math
import random
from math import sin, cos, pi, tau, sqrt
from pathlib import Path
import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
out = Path(__file__).resolve().parents[1] / 'Game/Models/Lantern.glb'
parts = {}
rng = random.Random(104401)


def pigment(name, rgb, rough=.64, metal=0, glow=0):
    m = bpy.data.materials.new(name)
    c = [((x / 255 + .055) / 1.055) ** 2.4 for x in bytes.fromhex(rgb)] + [1]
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


# Material names integrate with finishes.gd PBR SCANS & custom ritual finishes.
silk = pigment('robe_silk', 'd89e22', .58)
embroider = pigment('robe_gilt', 'e8c458', .36, .42)
ink = pigment('fabric', '181b22', .78)
bronze = pigment('rust', 'b9853b', .38, .72)
oxide = pigment('iron', '46352b', .48, .56)
leather = pigment('edge', '593721', .68)
cord = pigment('redink', 'ad261a', .62)
skin = pigment('master_skin', 'b67a57', .62)
lip = pigment('master_lip', '884c3e', .58)
hair = pigment('ghost_hair', '171414', .62)
grey = pigment('linen', '9e9986', .65)
lens = pigment('glass', '10141c', .15, .28)
paper = pigment('oldpaper', 'd4c6a5', .82)
flame = pigment('lampwarm', 'ffb53a', .2, glow=4.5)
core = pigment('lit', 'ffe49c', .22, glow=7.5)

# Student & Ghost materials (PBR matched to Chapter 1)
ash = pigment('flesh', '9e9885', .76)
coal = pigment('skirt', '1b1d22', .82)
chalk = pigment('shroud', '7c8082', .78)
eye_hollow = pigment('ghost_void', '090709', .92)
eye_glint = pigment('chalk', 'bfc0b2', .4, glow=.08)

# Beautiful female student ghost materials (pale rain-chilled porcelain, damp blouse, dark skirt, wet silky hair)
girl_skin = pigment('girl_skin', 'd7d2cb', .46)
girl_lip = pigment('girl_lip', '9e7b78', .42)
girl_blouse = pigment('girl_blouse', 'cfd6d8', .64)
girl_skirt = pigment('girl_skirt', '1c222b', .74)
girl_hair = pigment('girl_hair', '0e0d10', .34)
girl_lanyard = pigment('file', '1f4852', .66)


def add(obj, mat, smooth=True):
    parts.setdefault(group, []).append(obj)
    if len(obj.data.materials) == 0:
        obj.data.materials.append(mat)
    if smooth:
        for p in obj.data.polygons:
            p.use_smooth = True
    return obj


def build_mesh(v, f, uvs, mat, smooth=True):
    data = bpy.data.meshes.new('section')
    data.from_pydata(v, [], f)
    data.update()
    if uvs is not None:
        uv_layer = data.uv_layers.new(name='UVMap')
        for poly in data.polygons:
            for li, vi in zip(poly.loop_indices, poly.vertices):
                uv_layer.data[li].uv = uvs[vi]
    obj = bpy.data.objects.new('section', data)
    bpy.context.collection.objects.link(obj)
    return add(obj, mat, smooth)


def loft(rows, mat, folds=0.0, n=40, cap=True, uv_scale=1.6, deform=None):
    """Continuous UV-mapped lofted surface.
    Each row: (z, rx, ry, cy[, cx]).
    """
    v, f, uvs = [], [], []
    total_rows = len(rows)
    z0 = rows[0][0]
    for r_idx, row in enumerate(rows):
        z, rx, ry, cy = row[:4]
        cx = row[4] if len(row) > 4 else 0.0
        v_coord = (z - z0) * uv_scale
        for i in range(n):
            a = tau * i / n
            k = 1.0 + folds * (sin(7 * a + z * 2.4) + 0.45 * cos(13 * a - z * 1.7))
            px = cx + rx * k * sin(a)
            py = cy - ry * k * cos(a)
            pz = z
            if deform is not None:
                px, py, pz = deform(px, py, pz, a, r_idx / max(1, total_rows - 1))
            v.append((px, py, pz))
            uvs.append((i / n * uv_scale, v_coord))
            j = len(v) - 1
            h = j + 1 if i < n - 1 else j + 1 - n
            if r_idx > 0:
                f.append((j - n, h - n, h, j))
    if cap and total_rows >= 2:
        f.append(tuple(reversed(range(n))))
        f.append(tuple(range(len(v) - n, len(v))))
    return build_mesh(v, f, uvs, mat)


def tube_path(pts, radii, mat, n=16, cap=True, uv_scale=2.2):
    """Smooth continuous tube along 3D curve `pts` with per-point radius (float or (rx, ry))."""
    v, f, uvs = [], [], []
    dist = 0.0
    prev_p = None
    prev_u = Vector((1, 0, 0))
    for idx, (pt, rad) in enumerate(zip(pts, radii)):
        p = Vector(pt)
        if prev_p is not None:
            dist += (p - prev_p).length
        prev_p = p
        if idx == 0:
            tangent = (Vector(pts[1]) - p).normalized()
        elif idx == len(pts) - 1:
            tangent = (p - Vector(pts[idx - 1])).normalized()
        else:
            tangent = (Vector(pts[idx + 1]) - Vector(pts[idx - 1])).normalized()
        if tangent.length < 1e-6:
            tangent = Vector((0, 0, 1))
        up_ref = prev_u - tangent * prev_u.dot(tangent)
        if up_ref.length < 1e-4:
            alt = Vector((1, 0, 0)) if abs(tangent.x) < 0.85 else Vector((0, 1, 0))
            up_ref = alt - tangent * alt.dot(tangent)
        u_axis = up_ref.normalized()
        v_axis = tangent.cross(u_axis).normalized()
        prev_u = u_axis
        rx, ry = rad if isinstance(rad, tuple) else (rad, rad)
        for i in range(n):
            a = tau * i / n
            q = p + u_axis * (rx * cos(a)) + v_axis * (ry * sin(a))
            v.append((q.x, q.y, q.z))
            uvs.append((i / n * uv_scale, dist * uv_scale))
            j = len(v) - 1
            h = j + 1 if i < n - 1 else j + 1 - n
            if idx > 0:
                f.append((j - n, h - n, h, j))
    if cap and len(pts) >= 2:
        f.append(tuple(reversed(range(n))))
        f.append(tuple(range(len(v) - n, len(v))))
    return build_mesh(v, f, uvs, mat)


def ball(p, r, mat, n=20):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=n, ring_count=max(8, n // 2), location=p, calc_uvs=True)
    obj = bpy.context.object
    obj.scale = r
    return add(obj, mat)


def rod(a, b, r, mat, end=None, n=12):
    a_v, b_v = Vector(a), Vector(b)
    if (b_v - a_v).length < 1e-5:
        return None
    bpy.ops.mesh.primitive_cone_add(
        vertices=n, radius1=r, radius2=r if end is None else end,
        depth=(b_v - a_v).length, location=(a_v + b_v) / 2, calc_uvs=True
    )
    obj = bpy.context.object
    obj.rotation_euler = (b_v - a_v).to_track_quat('Z', 'Y').to_euler()
    return add(obj, mat)


def stroke(pts, r, mat, n=10):
    if len(pts) >= 2:
        tube_path(pts, [r] * len(pts), mat, n=n, cap=True)


def ribbon(pts, widths, normals_hint, mat):
    """Tapered hair ribbon with smooth UVs."""
    v, f, uvs = [], [], []
    dist = 0.0
    for idx, (pt, w) in enumerate(zip(pts, widths)):
        p = Vector(pt)
        if idx > 0:
            dist += (p - Vector(pts[idx - 1])).length
        if idx < len(pts) - 1:
            t = (Vector(pts[idx + 1]) - p).normalized()
        else:
            t = (p - Vector(pts[idx - 1])).normalized()
        side = t.cross(Vector(normals_hint)).normalized()
        if side.length < 1e-4:
            side = Vector((1, 0, 0))
        l_pt = p - side * w
        r_pt = p + side * w
        v.extend([(l_pt.x, l_pt.y, l_pt.z), (r_pt.x, r_pt.y, r_pt.z)])
        uvs.extend([(0.0, dist * 3.0), (1.0, dist * 3.0)])
        if idx > 0:
            k = 2 * idx
            f.append((k - 2, k - 1, k + 1, k))
    return build_mesh(v, f, uvs, mat)


def band(pts, w, mat):
    v, uvs = [], []
    for idx, (x, y, z) in enumerate(pts):
        for u_i, dx in enumerate((-.5, .5)):
            v.append((x + dx * w, y, z))
            uvs.append((float(u_i), idx * 0.35))
    f = [(i, i + 1, i + 3, i + 2) for i in range(0, len(v) - 2, 2)]
    return build_mesh(v, f, uvs, mat)


def trigram(x, y, z, r, bits, angle=0):
    def p(u, v):
        return x + r * (u * cos(angle) - v * sin(angle)), y, z + r * (v * cos(angle) + u * sin(angle))
    uv4 = [(0, 0), (1, 0), (1, 1), (0, 1)]
    for i in range(3):
        for l, h in ([(-1, -.17), (.17, 1)] if bits & (1 << i) else [(-1, 1)]):
            v_off = .41 * (i - 1)
            build_mesh([p(l, v_off - .123), p(h, v_off - .123), p(h, v_off + .123), p(l, v_off + .123)], [(0, 1, 2, 3)], uv4, ink, False)


# ==============================================================================
# 1. TAOIST MASTER (Mantle, Visage, Lantern) — Continuous PBR Robe & Details
# ==============================================================================
group = 'Mantle'
limbs = {}
for s in (-1, 1):
    start = len(parts.get(group, []))
    tube_path([(s * .125, 0, .06), (s * .11, 0, .42), (s * .10, 0, .78)], [.064, .074, .084], ink, n=16)
    ball((.132 * s, -.044, .058), (.068, .148, .054), ink)
    ball((.132 * s, -.044, .024), (.070, .150, .022), oxide)

    for piece in parts[group][start:]:
        limbs[piece] = 'leg'

def drape(x,y,z,a,t):
    # Pleats hang from the belt, accumulating weight and an uneven hem.
    w = min(1., max(0., (1.04-z)/.78))
    pleat = .013*sin(11*a+.8*z) + .006*cos(18*a-2*z)
    scallop = .012*sin(5*a) + .008*cos(9*a)
    return (x+w*pleat*sin(a), y-w*pleat*cos(a), z+w*w*scallop)

loft([(.11, .355, .245, .012), (.19, .344, .236, .012)], ink, .055, 96, deform=drape)
# Continuous robe from hem smoothly up over shoulders to collar (no disconnected shoulder balls!)
loft([
    (.185, .344, .235, .012),
    (.26, .335, .223, .009),
    (.34,  .320, .212, .005),
    (.46, .307, .203, .006),
    (.58,  .276, .186, .000),
    (.72, .245, .170, .000),
    (.88,  .212, .155, .000),
    (1.02, .188, .145, .000),
    (1.16, .212, .156, .000),
    (1.30, .258, .168, .002),
    (1.38, .272, .154, .004),
    (1.44, .218, .126, .006),
    (1.485, .135, .098, .004),
    (1.505, .084, .084, .000),
], silk, .041, 96, deform=drape)

for s in (-1, 1):
    front = [(.045 * s, -.265, .12), (.039 * s, -.242, .40), (.027 * s, -.196, .78),
             (.022 * s, -.164, 1.023), (.055 * s, -.190, 1.26), (.11 * s, -.154, 1.448), (.09 * s, -.038, 1.50)]
    band(front, .064, ink)
    stroke([(x + .029 * s, y - .003, z) for x, y, z in front], .0035, embroider, n=8)
    trigram(s * .15, -.152, 1.299, .054, 3 if s < 0 else 5, .11 * s)
    trigram(s * .16, -.169, .699, .068, 1 if s < 0 else 6, .10 * s)
    trigram(s * .192, -.211, .438, .070, 2 if s < 0 else 4, -.04 * s)

    start = len(parts[group])
    # Smooth continuous wide bell sleeve from shoulder into forearm cuff
    a, b, c = (s * .205, .004, 1.385), (s * .345, -.042, 1.135), (s * .392, -.286, 1.134 + .152 * s)
    v, f, uvs = [], [], []
    steps_t = [i/16 for i in range(17)]
    for row_i, t in enumerate(steps_t):
        cx = a[0] + (b[0] - a[0]) * min(1.0, t * 1.8) + max(0.0, t - 0.45) * (c[0] - b[0]) * 1.8
        cy_p = a[1] + (b[1] - a[1]) * (1 - (1 - t) ** 2) + (c[1] - b[1]) * (t ** 1.4)
        cz = a[2] + (b[2] - a[2]) * min(1.0, t * 1.6) + max(0.0, t - 0.5) * (c[2] - b[2]) * 2.0
        rad_s = .102 + .018 * sin(t * pi)
        for i in range(36):
            p = tau * i / 36
            k = cos(p)
            drape = (1 - k) * (.035 + .095 * (t ** 1.3))
            wave = .008 * cos(7 * p - t * 2) + .006*sin(29*t+3*p)*sin(pi*t)
            v.append((cx + (rad_s + wave) * sin(p), cy_p + .038 * drape, cz + (rad_s+wave) * 0.92 * k - drape))
            uvs.append((i / 36 * 1.5, row_i * 0.35))
            j = len(v) - 1
            q = j + 1 if i != 35 else j - 35
            if row_i:
                f.append((j - 36, q - 36, q, j))
    obj = build_mesh(v, f, uvs, silk)
    obj.data.materials.append(ink)
    for face in list(obj.data.polygons)[-36:]:
        face.material_index = 1
    ball((c[0], -.32, c[2]), (.044, .076, .050), skin)
    for i in range(4):
        ball((c[0] + .009 * s, -.382 + i * .020, c[2] - .011), (.035, .013, .035), skin, 10)
    ball((c[0] - .030 * s, -.352, c[2] + .022), (.020, .038, .024), skin)

    for piece in parts[group][start:]:
        limbs[piece] = 'arm'

loft([(.955, .206, .168, 0), (.985, .209, .172, 0), (1.045, .208, .172, 0)], embroider, .015)
for s in (-1, 1):
    band([(s * .082, -.248, .58 + s * .04), (s * .059, -.222, .768), (s * .018, -.206, 1.0)], .034, embroider)

# Shoulder strap, cloth pouch, wooden sword & brass bell
stroke([(-.15, -.084, 1.462), (-.097, -.180, 1.36), (.044, -.188, 1.143), (.245, -.065, .855)], .014, leather)
loft([(.68, .055, .085, -.044, .245), (.78, .084, .135, -.044, .245), (.88, .078, .122, -.044, .245), (.94, .042, .065, -.042, .240)], leather, .03, 24)
rod((-.262, .087, .754), (-.522, .24, 1.78), .021, oxide)
rod((-.482, .21, 1.627), (-.522, .24, 1.781), .024, cord)
rod((-.602, .21, 1.598), (-.364, .21, 1.658), .019, bronze)
group = 'HandBell'
rod((-.392, -.36, .981), (-.392, -.36, .872), .010, bronze)
rod((-.392, -.36, .80), (-.392, -.36, .91), .064, bronze, .018, 24)
ball((-.392, -.36, .79), (.016, .016, .020), oxide)
group = 'Mantle'
tube_path([(0, 0, 1.39), (0, -.01, 1.50), (0, -.015, 1.60)], [.080, .068, .064], skin, n=20)

group = 'Visage'
def master_face(x, y, z, a, t):
    front = max(0.0, -cos(a))
    # Subtle cheekbones, brow & nose contour
    cheek = math.exp(-((abs(x) - .058) / .028) ** 2 - ((z - 1.59) / .032) ** 2)
    socket = math.exp(-((abs(x) - .044) / .025) ** 2 - ((z - 1.625) / .022) ** 2)
    nose = math.exp(-(x / .018) ** 2 - ((z - 1.595) / .038) ** 2)
    y -= front * (.009 * cheek - .011 * socket + .022 * nose)
    return x, y, z

loft([
    (1.466, .052, .050, -.045),
    (1.505, .072, .078, -.036),
    (1.548, .088, .095, -.024),
    (1.595, .102, .112, -.008),
    (1.645, .104, .114, -.004),
    (1.705, .098, .110, .000),
    (1.752, .070, .086, .002),
], skin, 0.0, 44, deform=master_face)
ball((0, .042, 1.65), (.112, .094, .132), hair, 24)
for s in (-1, 1):
    ball((s * .103, .002, 1.588), (.020, .025, .042), skin, 14)
    # Round dark spectacles
    ball((s * .047, -.112, 1.622), (.042, .012, .041), bronze, 24)
    ball((s * .047, -.116, 1.622), (.038, .013, .037), lens, 24)
    rod((s * .086, -.114, 1.623), (s * .108, .008, 1.615), .004, bronze)
    rod((s * .016, -.124, 1.655), (s * .080, -.095, 1.670), .007, hair, .010)
    # Moustache & beard
    stroke([(s * .006, -.128, 1.548), (s * .038, -.118, 1.532), (s * .066, -.102, 1.506)], .0085, hair)
    for i in range(4):
        rod((s * (.022 + .014 * i), -.105 + .006 * i, 1.500 + .014 * i),
            (s * .018, -.092, 1.402 + .018 * i), .014, hair, .005)
rod((-.020, -.117, 1.626), (.020, -.117, 1.626), .0045, bronze)
ball((0, -.126, 1.568), (.018, .022, .020), skin, 14)
ball((0, -.090, 1.448), (.036, .036, .072), hair, 14)

# Tall folded Taoist hat with bagua emblem
loft([(1.685, .118, .130, .006), (1.722, .120, .130, .006)], ink, 0.0, 40)
loft([(1.720, .121, .131, .006), (1.815, .134, .129, .016), (1.925, .122, .118, .026)], silk, .012, 40)
for s in (-1, 1):
    band([(s * .135, .120, 1.255), (s * .090, .132, 1.590), (s * .086, .102, 1.855)], .062, ink)
for i in range(8):
    a = tau * i / 8
    trigram(-.062 * sin(a), -.132, 1.818 + .062 * cos(a), .017, i, a)
rod((0, -.134, 1.818), (0, -.137, 1.818), .039, ink, n=32)
rod((0, -.137, 1.818), (0, -.140, 1.818), .035, paper, n=32)

group = 'Lantern'
for s in (-1, 1):
    stroke([(.392, -.36, 1.30), (.392 + .088 * s, -.36, 1.213), (.392 + .104 * s, -.36, 1.11)], .0055, bronze)
for z, r in [(.808, .108), (.845, .105), (1.069, .106), (1.118, .076)]:
    rod((.392, -.36, z), (.392, -.36, z + .022), r, oxide, r * .91, 24)
    rod((.392, -.36, z), (.392, -.36, z + .004), r + .003, bronze, n=24)
rod((.392, -.36, 1.089), (.392, -.36, 1.124), .108, bronze, .044, 24)
rod((.392, -.36, .86), (.392, -.36, 1.07), .074, flame, .071, 16)
for i in range(8):
    a = i * pi / 4
    x, y = .392 + .083 * sin(a), -.36 + .083 * cos(a)
    rod((x, y, .854), (x, y, 1.086), .006, oxide)
    ball((x, y, .84), (.0055, .0055, .0055), core, 8)
stroke([(.392, -.36, .811), (.392, -.36, .742)], .005, cord)
rod((.392, -.36, .664), (.392, -.36, .757), .016, cord, .005)


# ==============================================================================
# 2. 39 STUDENTS (Student, Schoolbag, Exam, StudentHead, StudentHair)
#    Slender university student proportions, smooth shoulders, back-mounted bag
# ==============================================================================
group = 'Student'
for s in (-1, 1):
    # Trousers & shoes
    tube_path([(s * .092, 0, .055), (s * .088, -.005, .46), (s * .084, 0, .86)], [.052, .064, .074], coal, n=16)
    ball((.094 * s, -.036, .040), (.056, .122, .040), coal, 14)
    # Continuous slender sleeve -> forearm -> hand
    tube_path(
        [(s * .152, .004, 1.335), (s * .188, -.006, 1.19), (s * .202, -.014, 1.05)],
        [(.052, .056), (.052, .054), (.046, .046)],
        chalk, n=16
    )
    tube_path(
        [(s * .202, -.014, 1.055), (s * .210, -.018, .88), (s * .212, -.020, .77)],
        [.039, .034, .029],
        ash, n=14
    )
    ball((s * .213, -.021, .735), (.028, .020, .050), ash, 12)

# Slender anatomical student torso & sloping shoulders
loft([
    (.78,  .144, .102, .000),
    (.96,  .138, .096, .000),
    (1.16, .154, .106, .004),
    (1.30, .172, .110, .006),
    (1.365, .158, .096, .005),
    (1.405, .110, .078, .002),
    (1.430, .066, .066, .000),
], chalk, .018, 32)
# Shirt collar & neck
stroke([(-.074, -.068, 1.405), (0, -.112, 1.24), (.074, -.068, 1.405)], .008, coal)
tube_path([(0, 0, 1.40), (0, -.004, 1.53)], [.052, .047], ash, n=16)

group = 'Schoolbag'
# Clean student backpack mounted on the BACK (+Y in Blender = -Z in Godot)
loft([
    (.90,  .118, .052, .148),
    (.95,  .142, .074, .162),
    (1.20, .138, .072, .160),
    (1.28, .110, .056, .148),
    (1.32, .054, .032, .132),
], ink, .012, 24)
loft([
    (.93,  .098, .032, .225),
    (.97,  .112, .042, .235),
    (1.08, .108, .040, .233),
    (1.11, .078, .028, .222),
], leather, .008, 20)
for s in (-1, 1):
    stroke([
        (s * .095, .138, 1.25),
        (s * .116, .020, 1.388),
        (s * .126, -.098, 1.285),
        (s * .136, -.042, 1.02),
    ], .015, ink, n=8)

group = 'Exam'
band([(.232, -.044, .485), (.216, -.040, .755)], .192, paper)

group = 'StudentHead'
def student_face(x, y, z, a, t):
    front = max(0.0, -cos(a))
    socket = math.exp(-((abs(x) - .038) / .022) ** 2 - ((z - 1.565) / .019) ** 2)
    cheek = math.exp(-((abs(x) - .052) / .025) ** 2 - ((z - 1.530) / .025) ** 2)
    nose = math.exp(-(x / .014) ** 2 - ((z - 1.540) / .028) ** 2)
    mouth = math.exp(-(x / .020) ** 2 - ((z - 1.496) / .013) ** 2)
    y -= front * (.007 * cheek - .014 * socket + .015 * nose - .007 * mouth)
    return x, y, z

loft([
    (1.420, .044, .044, -.032),
    (1.465, .068, .074, -.022),
    (1.515, .084, .092, -.010),
    (1.575, .090, .098, -.005),
    (1.635, .085, .093, .008),
    (1.680, .046, .058, .015),
], ash, 0.0, 32, deform=student_face)
ball((0, .018, 1.592), (.096, .102, .106), hair, 18)
for s in (-1, 1):
    ball((s * .088, 0, 1.548), (.013, .017, .026), ash, 10)
    ball((s * .037, -.097, 1.564), (.020, .009, .013), eye_hollow, 12)
    ball((s * .037, -.104, 1.565), (.0038, .0032, .0038), eye_glint, 8)
ball((0, -.099, 1.495), (.015, .007, .008), eye_hollow, 10)

group = 'StudentHair'
# Keep hair closely fitted around head so neck rotation never swings a rigid back-slab over shoulders!
for s in (-1, 1):
    for i in range(6):
        u = i / 5.0
        ribbon(
            [
                (s * (.052 + u * .038), -.042 + u * .065, 1.62),
                (s * (.072 + u * .030), -.046 + u * .070, 1.50),
                (s * (.066 + u * .026), -.038 + u * .068, 1.38 + .025 * cos(i * 3)),
            ],
            [.020, .017, .006],
            (0, 1, 0),
            hair
        )
loft([(1.39, .096, .062, .062), (1.50, .100, .070, .058), (1.62, .092, .066, .045)], hair, .014, 20)


# ==============================================================================
# 3. VEILED FEMALE UNIVERSITY STUDENT GHOST (GirlSeated, GirlHead, Curl)
#    Slender, graceful young female student hugging her knees on the bench.
#    Origin z=0 is the bench seat surface. Long wet black hair completely veils
#    her eyes & upper/mid face so Tài cannot recognize she is Trúc.
# ==============================================================================
group = 'GirlSeated'
# Seated hips & pleated dark university skirt draped naturally on bench seat (z=0..0.24)
def skirt_hem(x, y, z, a, t):
    pleat = .006 * sin(18 * a) * (1.0 - t)
    # Elongate slightly forward (-Y in Blender = +Z in Godot) to wrap under thighs
    if cos(a) > 0:
        y -= .11 * (1.0 - t * 0.65) * cos(a)
    return x * (1.0 + pleat), y * (1.0 + pleat), z

loft([
    (.005, .178, .155, -.035),
    (.065, .172, .152, -.030),
    (.145, .152, .138, -.018),
    (.225, .128, .116, -.005),
], girl_skirt, .014, 44, deform=skirt_hem)

# Slender female torso in damp collared student blouse, leaning gently forward toward knees
loft([
    (.210, .122, .094, -.004),
    (.310, .114, .086, -.022),
    (.425, .132, .096, -.044),
    (.525, .148, .098, -.062),
    (.585, .138, .084, -.068),
    (.622, .078, .066, -.072),
], girl_blouse, .015, 40)

# Neat damp shirt collar, V-neck opening & subtle student lanyard strap disappearing under hair
for s in (-1, 1):
    band([(s * .058, -.088, .620), (s * .076, -.128, .582), (s * .022, -.156, .515)], .026, girl_blouse)
    stroke([(s * .042, -.082, .618), (s * .018, -.162, .485)], .0055, girl_lanyard, n=8)
# Slender graceful neck
tube_path([(0, -.070, .608), (0, -.084, .668), (0, -.092, .718)], [.048, .043, .042], girl_skin, n=22)

# Bent legs hugging knees on the bench (natural thighs -> rounded knees -> slender bare calves & bare feet)
for s in (-1, 1):
    kx = s * .066 + (.005 if s > 0 else -.003)
    hip_p = (s * .082, -.030, .085)
    mid_thigh = (s * .074, -.165, .245)
    knee_p = (kx, -.285, .415)
    # Upper thigh covered by skirt hem, lower thigh/knee/calf bare pale rain-wet skin
    tube_path([hip_p, mid_thigh], [(.068, .064), (.060, .058)], girl_skirt, n=20)
    tube_path(
        [
            (s * .072, -.185, .270),
            knee_p,
            (kx * .94, -.298, .255),
            (kx * .88, -.288, .115),
            (kx * .84, -.278, .035),
        ],
        [(.056, .054), (.051, .052), (.046, .048), (.036, .038), (.029, .031)],
        girl_skin, n=22
    )
    # Delicate bare foot resting on bench edge
    tube_path(
        [(kx * .84, -.278, .032), (kx * .82, -.328, .018), (kx * .80, -.372, .012)],
        [(.030, .024), (.032, .018), (.024, .011)],
        girl_skin, n=16
    )

# Slender arms in short blouse sleeves wrapping gracefully AROUND her shins (hands gently clasped, zero clipping)
for s in (-1, 1):
    wrist_z = .235 + (.018 if s > 0 else -.008)
    # Short blouse sleeve over upper shoulder/arm
    tube_path(
        [
            (s * .136, -.066, .568),
            (s * .158, -.115, .492),
            (s * .166, -.162, .425),
        ],
        [(.046, .048), (.045, .046), (.042, .042)],
        girl_blouse, n=18
    )
    # Bare slender forearm curving around the outside of her knee to clasp in front of her shins
    tube_path(
        [
            (s * .164, -.166, .420),
            (s * .156, -.255, .325),
            (s * .112, -.336, .265),
            (s * .038, -.354, wrist_z),
            (-s * .022, -.352, wrist_z - .008),
        ],
        [.034, .031, .027, .023, .020],
        girl_skin, n=18
    )
    # Delicate slender fingers resting over opposite wrist/shin
    for f_i in range(4):
        fz = wrist_z - .018 + f_i * .009
        stroke([
            (-s * .022, -.352, fz),
            (-s * .054, -.346, fz - .003),
            (-s * .076, -.336, fz - .006),
        ], .0052 - f_i * .0004, girl_skin, n=8)

# Keep an empty minimal 'Curl' node at origin so any legacy reference stays valid without ugly tubes
group = 'Curl'
ball((0, -.05, .05), (.002, .002, .002), girl_skirt, 6)

# GirlHead: local origin at (0, 0, 0) so rotating GirlHead in Godot pivots cleanly around her neck!
# Placed in Godot at GirlSeated + Vector3(0, 0.715, 0.095)
group = 'GirlHead'
def pretty_veiled_face(x, y, z, a, t):
    # Soft, delicate young woman's oval jawline, gentle closed lips & small nose bridge
    front = max(0.0, -cos(a))
    # Taper lower face into a graceful heart/oval chin
    jaw_taper = max(0.0, (.075 - z) / .095)
    x *= 1.0 - 0.24 * (jaw_taper ** 1.3)
    cheek = math.exp(-((abs(x) - .044) / .024) ** 2 - ((z - .068) / .026) ** 2)
    nose = math.exp(-(x / .012) ** 2 - ((z - .068) / .026) ** 2)
    nose_tip = math.exp(-(x / .009) ** 2 - ((z - .052) / .011) ** 2)
    upper_lip = math.exp(-(x / .017) ** 2 - ((z - .030) / .0065) ** 2)
    lower_lip = math.exp(-(x / .015) ** 2 - ((z - .021) / .0065) ** 2)
    chin = math.exp(-(x / .018) ** 2 - ((z - .002) / .013) ** 2)
    eye_hollow_soft = math.exp(-((abs(x) - .029) / .018) ** 2 - ((z - .088) / .014) ** 2)
    y -= front * (.009 * cheek + .014 * nose + .009 * nose_tip + .005 * upper_lip + .0045 * lower_lip + .005 * chin - .007 * eye_hollow_soft)
    return x, y, z

loft([
    (-.014, .024, .026, -.018),
    (.002,  .046, .054, -.020),
    (.024,  .064, .072, -.016),
    (.052,  .076, .084, -.010),
    (.084,  .082, .090, -.004),
    (.118,  .083, .092, .002),
    (.152,  .076, .086, .008),
    (.178,  .048, .058, .012),
], girl_skin, 0.0, 48, deform=pretty_veiled_face)

# Soft closed pale-rose lips (gentle, poignant, zero horror distortion)
stroke([(-.016, -.083, .025), (-.007, -.089, .027), (0, -.088, .0265), (.007, -.089, .027), (.016, -.083, .025)], .0036, girl_lip, n=8)
stroke([(-.013, -.082, .022), (0, -.088, .0205), (.013, -.082, .022)], .0034, girl_lip, n=8)

# Inner dark hair cap so zero scalp gaps ever show through from any camera angle
ball((0, .006, .106), (.086, .093, .092), girl_hair, 24)
# Inner curtain veil strictly over forehead, eyes & nose bridge (z=0.048..0.150),
# leaving her delicate pale oval chin & soft closed pale-rose lips subtly visible beneath the wet strands!
loft([
    (.048, .083, .091, -.011),
    (.076, .086, .096, -.010),
    (.112, .088, .096, -.004),
    (.150, .082, .090, .004),
], girl_hair, .016, 36, cap=False)

# 360+ silky, rain-soaked long black hair strands cascading down over her eyes & face,
# draping cleanly IN FRONT of her blouse/shoulders onto her knees without clipping!
for i in range(360):
    if i < 165:
        a = pi + rng.uniform(-1.18, 1.18)
        front_veil = True
    else:
        a = rng.uniform(0, tau)
        front_veil = cos(a) < -0.25

    # Center-most strands over nose/mouth end in wet tapered wisps just past her chin/neck (.15..27m),
    # while side-front & cheek curtains fall long (.36..52m) onto her knees — hiding her eyes/identity
    # while letting her delicate feminine jawline & lips peek faintly under the wet veil!
    center_face = front_veil and abs(sin(a)) < 0.36
    if center_face and i % 3 != 0:
        length = rng.uniform(.14, .24)
    elif front_veil:
        length = rng.uniform(.33, .48)
    else:
        length = rng.uniform(.38, .56)

    clump = .004 * sin(i * 1.7)
    rad_off = rng.uniform(.001, .009)
    pts = [
        (.018 * sin(a), .008 + .022 * cos(a), .182 + rng.uniform(-.003, .004)),
        (.056 * sin(a), .004 + .062 * cos(a), .166),
        ((.085 + rad_off) * sin(a) + clump, (.097 + rad_off) * cos(a), .132),
        ((.090 + rad_off) * sin(a) + clump, (.103 + rad_off) * cos(a), .092),
    ]
    phase = rng.uniform(0, tau)
    for j in range(10):
        t = (j + 1) / 10.0
        spread = 1.0 + (0.22 * t if not center_face else 0.06 * t)
        sway_x = .004 * sin(phase + 7.5 * t)
        # Clear her blouse chest (-Y forward in Blender) so hair never clips into shirt fabric!
        forward_drip = -.052 * (t ** 1.15) if front_veil else .015 * t * cos(a)
        px = (.090 + rad_off) * spread * sin(a) + clump + sway_x
        py = (.102 + rad_off) * cos(a) + forward_drip + .0035 * cos(phase + 6 * t)
        pz = .088 - t * length
        pts.append((px, py, pz))

    w0 = rng.uniform(.0030, .0076)
    widths = [w0 * .55, w0 * .9, w0, w0] + [w0 * (1.0 - ((j + 1) / 10.0) ** 2.1) * .94 + .0004 for j in range(10)]
    normal_hint = (cos(a), -sin(a), 0.15)
    ribbon(pts, widths, normal_hint, girl_hair)


# Keep the entire robe as a single skin. All joints point up in bind pose so
# their local X axis can describe flexion on both sides in Godot.
arm_data = bpy.data.armatures.new("CourtRig")
rig = bpy.data.objects.new("Bearer", arm_data)
bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
bones = {}


def joint(name, point, parent=None):
    b = arm_data.edit_bones.new(name)
    b.head = point
    b.tail = Vector(point) + Vector((0, 0, .085))
    if parent:
        b.parent = bones[parent]
    bones[name] = b


joint("Hips", (0, 0, .84))
joint("Spine", (0, 0, 1.), "Hips")
for side, suffix in [(-1, 'L'), (1, 'R')]:
    joint("Thigh"+suffix, (.112*side, 0, .84), "Hips")
    joint("Shin"+suffix, (.119*side, -.021, .45), "Thigh"+suffix)
    joint("Shoe"+suffix, (.132*side, 0, .075), "Shin"+suffix)
    joint("Arm"+suffix, (.205*side, -.004, 1.385), "Spine")
    joint("Elbow"+suffix, (.345*side, -.064, 1.135), "Arm"+suffix)
    joint("Fold"+suffix, (.136*side, 0, .835), "Hips")
bpy.ops.object.mode_set(mode='OBJECT')


def blend(x, a, b):
    t = min(1., max(0., (x-a)/(b-a)))
    return t*t*(3.-2.*t)


bpy.context.view_layer.update()
for piece in parts['Mantle']:
    kind = limbs.get(piece)
    groups = {k: piece.vertex_groups.new(name=k) for k in bones}
    low = max((piece.matrix_world @ v.co).z for v in piece.data.vertices) < .13
    for v in piece.data.vertices:
        x, y, z = piece.matrix_world @ v.co
        side = "L" if x < 0 else "R"
        if kind == 'leg':
            f = blend(z, .35, .55)
            weights = {"Shoe"+side: 1.} if low else {"Thigh"+side: f, "Shin"+side: 1.-f}
        elif kind == 'arm':
            f = blend(-y, .062, .207)
            weights = {"Arm"+side: 1.-f, "Elbow"+side: f}
        else:
            a = blend(z, .925, 1.17)
            b = 1.-blend(z, .22, .85)
            # Adjacent cloth panels share the middle seam, with no hard split.
            f = blend(x, -.17, .17)
            weights = {"Spine": a, "Hips": 1.-a-b, "FoldL": b*(1.-f), "FoldR": b*f}
        for name, weight in weights.items():
            if weight > .00001:
                groups[name].add([v.index], weight, 'REPLACE')

# Join & export GLB
for name, pieces in parts.items():
    valid_pieces = [p for p in pieces if p is not None]
    if not valid_pieces:
        continue
    bpy.ops.object.select_all(action='DESELECT')
    for piece in valid_pieces:
        piece.select_set(True)
    bpy.context.view_layer.objects.active = valid_pieces[0]
    if len(valid_pieces) > 1:
        bpy.ops.object.join()
    o = valid_pieces[0]
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    o.name = name
    if name == "Mantle":
        o.parent = rig
        o.modifiers.new('Deform', 'ARMATURE').object = rig

bpy.ops.export_scene.gltf(
    filepath=str(out),
    export_format='GLB',
    export_texcoords=True,
    export_normals=True,
    export_animations=False,
    export_cameras=False,
)
print('Exported', out, out.stat().st_size, 'bytes')
