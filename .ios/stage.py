"""Create an isolated Godot project using the existing touch controls and mobile loader."""
from pathlib import Path
import shutil
import subprocess
import sys

ios = Path(__file__).resolve().parent
root = ios.parent
mobile = root / ".apk"
dest = Path(sys.argv[1]).resolve()
if dest.is_relative_to(root / "Photorealistic/Game"):
    sys.exit("Use a destination outside the source folder")
shutil.copytree(root / "Photorealistic/Game", dest,
                ignore=shutil.ignore_patterns(".godot", "android", "export_credentials.cfg", "*.bak"))
for name in ("level_load.gd", "touch.gd"):
    shutil.copyfile(mobile / name, dest / "Scripts" / name)
shutil.copyfile(mobile / "touch_test.gd", dest / "touch_test.gd")
shutil.copyfile(root / "Photorealistic/QA/release/G_Corridor.png", dest / "Menu.png")
shutil.copyfile(ios / "export_presets.cfg", dest / "export_presets.cfg")
subprocess.run(["patch", "-p1", "-F", "0", "-i", str(mobile / "mobile.patch")],
               cwd=dest, check=True, stdin=subprocess.DEVNULL)
for folder in ("Materials", "Props"):
    for path in (dest / folder).rglob("*.import"):
        path.write_text(path.read_text().replace("process/size_limit=0\n", "process/size_limit=512\n"))

def change(name, old, new):
    p = dest / name
    s = p.read_text()
    if s.count(old) != 1:
        sys.exit(f"Check the mobile source in {name} before exporting: {old}")
    p.write_text(s.replace(old, new))

# Mobile / Forward+ exports require the A12 device capability on iOS.
change("project.godot", '"4.8", "Mobile"', '"4.8", "GL Compatibility"')
for key in ("rendering_method", "rendering_method.mobile"):
    change("project.godot", key+'="mobile"', key+'="gl_compatibility"')
change("project.godot", "handheld/orientation=0", "handheld/orientation=4")
change("project.godot", "DiemDanhPreview", "DiemDanhIOS")
change("Scripts/main.gd", "func apply_options() -> void:", """func apply_options() -> void:
	if OS.has_feature("ios"):
		Engine.max_fps = 30 if settings.detail == 0 else 60""")
change("Scripts/interface.gd", "ratio = minf(size.x/1600.,size.y/900.)", """var usable := size
	if OS.has_feature("ios"):
		usable = preload("res://Scripts/ios_layout.gd").centered_size(size,
			DisplayServer.window_get_size(), DisplayServer.get_display_safe_area())
	ratio = minf(usable.x/1600.,usable.y/900.)""")
shutil.copyfile(ios / "ios_layout.gd", dest / "Scripts/ios_layout.gd")
shutil.copyfile(ios / "layout_test.gd", dest / "layout_test.gd")
change("project.godot", "quality/screen_space_aa=1", "quality/screen_space_aa=0")
change("Scripts/main.gd", "Viewport.SCREEN_SPACE_AA_FXAA", "Viewport.SCREEN_SPACE_AA_DISABLED")
