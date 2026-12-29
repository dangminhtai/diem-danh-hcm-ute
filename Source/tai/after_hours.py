"""Blender 5.1. Story props in metres for the editable scene and the Godot build.

Run with -- <blender-anything>/scripts/blender. Frames are in the classroom
coordinate system. A dial's local -Y points out of its face, +Z is up.
"""
import math
import sys
from math import sin, cos, pi, tau
from pathlib import Path

import bpy
from mathutils import Matrix

sys.path.insert(0, sys.argv[sys.argv.index("--") + 1])
import kit

ROOT = Path(__file__).resolve().parents[2]
GAME = ROOT / "Photorealistic/Game"
OUTPUT = ROOT / "Rebuilt"
TOP = 12.75
FRONT = Matrix.Rotation(pi / 2, 3, "X")
box, turn, line = kit.box, kit.lathe, kit.tube
X = lambda a: Matrix.Rotation(a, 3, "X")
Y = lambda a: Matrix.Rotation(a, 3, "Y")


def finish(name, at, yaw, source, status="guessed"):
    """Bake only this prop's modifiers. Keep an origin for animation in the engine."""
    parts = list(bpy.data.collections["Work"].objects)
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.convert(target="MESH")
    if len(parts) > 1:
        bpy.ops.object.join()
    obj = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    obj.name = obj.data.name = name
    obj.location = (at[0], -at[2], at[1])
    obj.rotation_euler.z = yaw
    kit.evidence(obj, status, source)
    bpy.data.collections["Work"].objects.unlink(obj)
    bpy.data.collections["AfterHours"].objects.link(obj)
    return obj


def dial_text(word, x, z, size, material, depth=.043):
    label = bpy.data.curves.new(word, "FONT")
    label.font = font
    label.body = word
    label.size = size
    label.align_x = label.align_y = "CENTER"
    label.resolution_u = 4
    label.materials.append(material)
    return kit.place(kit.link(bpy.data.objects.new(word, label)), (x, -depth, z), FRONT)


def clock():
    # Hands are deliberately close. Short wide hour hand, longer narrow minute.
    centre = (23.664, TOP + 3.327, -13.431)
    source = "Story request • stalled analogue clock at 02:14 above the A5-401 board"
    turn("Enamel lip", [(.442, -.042), (.46, -.031), (.469, .03),
         (.461, .055), (.447, .067), (.427, .066), (.418, .049), (.418, .031)],
         (0, 0, 0), rim, 96, FRONT)
    turn("Inner reveal", [(.432, .033), (.425, .056), (.419, .059), (.413, .048),
         (.411, .04)], (0, 0, 0), trim, 96, FRONT)
    turn("Face", [(.414, .025), (.414, .041)], (0, 0, 0), ivory, 96, FRONT)
    for i in range(60):
        a = i * tau / 60
        big = i % 5 == 0
        r = .381 if big else .393
        box("Mark", (r * sin(a), -.042, r * cos(a)),
            (.014 if big else .005, .001, .044 if big else .018), ink, R=Y(a), bevel=0)
        if big:
            dial_text(str(i // 5 or 12), .304 * sin(a), .304 * cos(a), .111, ink)
    dial_text("QUARTZ", 0, -.147, .028, trim)
    for angle, length, w, d in [(67, .224, .035, .049), (84, .373, .019, .054)]:
        a = math.radians(angle)
        mid = (length - .047) * .5
        box("Hand", (mid * sin(a), -d, mid * cos(a)), (w, .004, length + .047),
            ink, R=Y(a), bevel=.0015)
    turn("Pin", [(.032, .049), (.033, .058), (.027, .06)], (0, 0, 0), ink, 36, FRONT)
    finish("WallClock", centre, pi/2, source)
    box("Needle", (0, -.063, .139), (.007, .003, .458), red, bevel=.001)
    turn("Counterweight", [(.014, .06), (.014, .064)], (0, 0, -.078), red, 16, FRONT)
    turn("Jewel", [(.019, .06), (.017, .067)], (0, 0, 0), red, 24, FRONT)
    hand = finish("SecondHand", centre, pi/2, source)
    hand.rotation_euler.y = math.radians(198)


def chair(name, pos, yaw):
    # Slotted seat like the lecture room in the reference, not an office chair.
    for s in [-1, 1]:
        for k in [-1, 1]:
            x, y = s*.179, k*.166
            line("Leg", [(s*.21, k*.197, .016), (x, y, .363), (x, y*.88, .42)], .014, bone)
            turn("Cap", [(.017, .001), (.018, .024), (.017, .034)], (s*.21, k*.197, 0), ink, 10)
        line("Stay", [(s*.18, -.16, .403), (s*.18, .15, .403),
             (s*.18, .217, .449), (s*.18, .269, .832)], .014, bone)
    box("Seat", (0, 0, .446), (.444, .437, .038), wood, bevel=.018)
    for i in range(6):
        h = .542 + i*.06
        box("Bent ply", (0, .19 + (h-.446)*.149, h), (.425, .028, .045), wood, R=X(-.144), bevel=.011)
    for s in [-1, 1]:
        box("Edging", (.183*s, .226, .691), (.071, .03, .343), wood, R=X(-.144), bevel=.013)
        for h in [.58, .799]:
            turn("Rivet", [(.006, -.001), (.006, .004)], (s*.18, .17+(h-.446)*.149, h), trim, 8, FRONT)
    finish(name, pos, yaw, "PXlK5z4uuo8 frame 150 • slotted back, light enamel frame, interpreted size and placement", "estimated")


def desk_props():
    # Half-finished drink and dog-eared answer sheet, without a name.
    turn("Cup", [(.032, 0), (.033, .004), (.041, .113), (.042, .119)],
         (0, 0, 0), paper, 30)
    turn("Sleeve", [(.0368, .051), (.0395, .087)], (0, 0, 0), teal, 30)
    turn("Lid", [(.043, .117), (.044, .12), (.044, .124), (.041, .126),
         (.037, .133), (.034, .134)], (0, 0, 0), ivory, 30)
    line("Straw", [(.008, 0, .134), (.018, .003, .182), (.044, .007, .208)], .0038, teal)
    for i in range(3):
        box("Page", (.29, -.076, .0015+.002*i), (.21, .297, .0017), paper, rz=.046*i, bevel=0)
    for i in range(11):
        box("Rule", (.29, -.162+i*.016, .0066), (.17, .0009, .00025), trim, rz=.092, bevel=0)
    line("Pen", [(.2, -.116, .012), (.342, -.054, .012)], .0055, navy, smooth_path=False)
    finish("UnfinishedTest", (25.12, TOP+.858, -13.849), pi/2, "Story • a drink and an unfinished marking sheet on the lecturer’s desk")
    # A jacket hanging from a chair, with a darker folded hood behind it.
    def folds(u, v):
        x = (u-.5) * (.51+.053*sin(pi*v))
        d = .018*sin(23*u+2*v) + .009*sin(59*u-v)
        return (x, .273 + .054*sin(pi*v) + d + .075*cos(pi*v),
                .204+.693*v+.041*sin(7*u)*((1-v)**3)-.056*(2*u-1)**2)
    kit.grid("Hanging cloth", folds, 32, 15, navy, .006)
    for s in [-1, 1]:
        line("Sleeve", [(s*.166,.247,.807), (s*.235,.212,.711), (s*.234,.158,.505),
             (s*.204,.034,.447)], .054, navy)
        line("Seam", [(s*.175,.207,.851), (s*.258,.161,.715), (s*.263,.12,.53),
             (s*.223,.022,.483)], .0037, teal)
    kit.lump("Hood", (0, .255, .916), (.151, .149, .174), navy, seed=19, amp=.075)
    line("Hem", [(-.118,.171,.927), (-.014,.125,.864), (.128,.177,.928)], .009, teal)
    finish("LeftBehind", (28.84, TOP, -16.185), -pi/2, "Story • a hood on a chair resembles a student from the door")

def apparitions():
    # One inexpensive silhouette, instanced for a moment at the rows of desks.
    # This is a shadow, with no identifiable person or face.
    def oval(pos, w, depth, h):
        ob = turn("Contour", [(cos(a)*w, sin(a)*h)
                  for a in [(-.499+i*.998/10)*pi for i in range(11)]], pos, shadow, 16)
        ob.scale.y = depth/w
    oval((.016,-.067,1.245), .105, .119, .143)
    oval((0,0,.864), .201, .119, .307)
    oval((0,-.025,1.122), .066, .069, .09)
    for s in [-1,1]:
        line("Shoulder", [(.13*s,0,1.048), (.217*s,-.067,.961),
             (.192*s,-.273,.83), (.098*s,-.474,.809)], .051, shadow)
    finish("Examinee", (29.47, TOP, -13.152), -pi/2, "Story • transient, unidentifiable seated silhouette")
    # Only fingers and a sliver of palm curl around the closing lift panel.
    box("Palm", (-.037, .002, 0), (.072, .052, .102), skin, bevel=.023)
    for i, reach in enumerate([.059, .079, .087, .076]):
        z = -.036+i*.0238
        line("Finger", [(-.05, .012, z), (-.006, -.018, z), (.011, -.043, z),
             (reach*.68, -.052, z+.006), (reach, -.038, z+.002)], .0096, skin)
        box("Nail", (reach-.009,-.049,z+.004), (.013, .004, .011), bone, rz=.61, bevel=.0016)
    finish("Fingers", (20.533, TOP+1.51, -1.19), pi/2, "Story • an unreachable hand around a lift door")


def heel():
    # A snapped black heel and a couple of drops near, not attached to, the phone.
    turn("Heel", [(.008,0),(.008,.014),(.009,.055),(.018,.079),(.028,.091),
         (.029,.098)], (0, 0, .022), ink, 18, Y(pi*.446))
    turn("Scuff", [(.008,0),(.008,.004)], (0, 0, .022), trim, 14, Y(pi*.446))
    for d in [-1,1]:
        line("Pin", [(.089,.009*d,.038),(.11,.011*d,.043)], .0018, trim, smooth_path=False)
    for x,y,r in [(.088,.044,.017),(.12,.021,.009),(.105,.078,.005),(.148,.03,.003)]:
        turn("Drop", [(r,.001),(r*.93,.002),(r*.67,.0027)], (x,y,0), stain, 12)
    finish("Heel", (56.66, 2.126, -14.92), 1.75, "Story prop • no identification or association with the handset")


def build():
    global font, rim, trim, ink, red, ivory, wood, bone, paper, teal, navy, shadow, skin, stain
    bpy.ops.wm.read_factory_settings(use_empty=True)
    kit.collection("AfterHours")
    kit.collection("Work")
    font = bpy.data.fonts.load(str(GAME/"Typography/BeVietnamPro-Bold.ttf"))
    def mat(name, rgb, rough=.6, metal=0):
        return kit.mat(name, kit.srgb(*rgb), rough=rough, metal=metal)
    rim = mat("BottleGreen", (25,52,55), .29, .28)
    trim = mat("Nickel", (158,152,137), .27, .73)
    ink = mat("Carbon", (19,23,24), .54)
    red = mat("Vermilion", (186,43,22), .34)
    ivory = mat("ClockIvory", (232,226,205), .82)
    bone = mat("PaintedSteel", (183,182,163), .33, .22)
    wood = mat("Ply", (175,93,41), .42)
    paper = mat("PaperCup", (215,209,186), .84)
    teal = mat("Petrol", (45,106,107), .66)
    navy = mat("NightBlue", (37,53,68), .92)
    shadow = mat("Absence", (7,11,15), 1.)
    skin = mat("Cold", (169,162,148), .71)
    stain = mat("Oxblood", (91,10,12), .19)
    clock()
    chair("EmptySeat", (24.403, TOP, -14.65), pi/2+.025)
    chair("Scrape", (31.414, TOP, -13.935), -pi/2-.093)
    desk_props()
    apparitions()
    heel()
    # Each object's origin and name is a contract with the in-game choreography.
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=str(GAME/"Models/AfterHours.glb"), export_format="GLB",
        use_selection=True, export_yup=True, export_animations=False, export_cameras=False,
        export_lights=False, export_extras=True, export_apply=True)
    kit.write_evidence(OUTPUT/"D104_Props.md")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(OUTPUT/"A5-401_Props.blend"), compress=True)


if __name__ == "__main__":
    build()
