#!/usr/bin/env bash
# Produce an Xcode project and an unsigned device build. No signing credentials used.
set -euo pipefail
cd "$(dirname "$0")/.."
repo=$PWD
out="${1:-$PWD/dist/ios}"
mkdir -p "$out"
out=$(cd "$out" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
game="$work/Game"
xcode="$work/Xcode"
mkdir "$xcode"
python3 .ios/stage.py "$game"

download() {
  curl -fLsS --retry 3 -o "$work/$1" "https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_$1"
  echo "$2  $work/$1" | shasum -a 256 -c -
}
if [[ $(uname -s) == Linux ]]; then
  download linux.x86_64.zip df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893
  unzip -q "$work/linux.x86_64.zip" -d "$work"
  godot="$work/Godot_v4.8-stable_linux.x86_64"
  chmod +x "$godot"
else
case "$(uname -m)" in
  arm64) hash=dfeed8673bc0795672fd895cec7ec0b0a7fe11185b1bff75cfe9883af6f1868a ;;
  x86_64) hash=257f25b6b488a922db01ada7bb417284d77b8655cde27bb7f52a2835db39fdde ;;
  *) exit 1 ;;
esac
editor="macos.$(uname -m).zip"
download "$editor" "$hash"
ditto -x -k "$work/$editor" "$work"
godot="$work/Godot.app/Contents/MacOS/Godot"
fi
download export_templates.tpz b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78
unzip -qj "$work/export_templates.tpz" templates/ios.zip -d "$work"
printf '\ncustom_template/release="%s/ios.zip"\ncustom_template/debug="%s/ios.zip"\n' "$work" "$work" >> "$game/export_presets.cfg"

run_game() {
  "$godot" --headless --path "$game" "$@" 2>&1 | tee "$work/game.log"
  if grep -E 'SCRIPT ERROR:|^ERROR:' "$work/game.log"; then exit 1; fi
}
run_game --import
for suite in storage navigation controls systems route resume cinema; do
  run_game --fixed-fps 60 --quit-after 30000 -- "--qa=$suite"
  grep -E "QA: FINISH $suite PASSES [1-9][0-9]* FAILURES 0" "$work/game.log"
done
for test in touch layout; do
  run_game --script "res://${test}_test.gd"
  grep -F ' PASS' "$work/game.log"
  rm -f "$game/${test}_test.gd" "$game/${test}_test.gd.uid"
done
run_game --export-release iOS "$xcode/DiemDanh.ipa"
cd "$xcode"
# Godot requires a non-empty team on export, but team selection belongs to Xcode.
python3 - <<'PYTHON'
from pathlib import Path
p = Path('DiemDanh.xcodeproj/project.pbxproj')
p.write_text(p.read_text().replace("UNASSIGNED", '""'))
# Launch on a personal device with the development signing configuration.
# Keep the exported game data, archive and distribution settings in Release.
scheme = Path("DiemDanh.xcodeproj/xcshareddata/xcschemes/DiemDanh.xcscheme")
import xml.etree.ElementTree as ET
tree = ET.parse(scheme)
tree.find("LaunchAction").set("buildConfiguration", "Debug")
assert tree.find("ArchiveAction").get("buildConfiguration") == "Release"
tree.write(scheme, encoding="UTF-8", xml_declaration=True)
import plistlib
info = Path("DiemDanh/DiemDanh-Info.plist")
app = plistlib.loads(info.read_bytes())
for key in ("NSCameraUsageDescription", "NSMicrophoneUsageDescription", "NSPhotoLibraryUsageDescription"):
    if app.get(key) == "":
        del app[key]
info.write_bytes(plistlib.dumps(app, sort_keys=False))
assert Path('DiemDanh.pck').stat().st_size > 1000000
PYTHON
find . -name '*.xcframework' -print
find . -name '*simulator*' -type d | head -20
cd "$work"
zip -qry "$work/DiemDanh-Xcode.zip" Xcode
mv "$work/DiemDanh-Xcode.zip" "$out/"
unzip -tq "$out/DiemDanh-Xcode.zip"
if [[ $(uname -s) == Darwin ]]; then
  bash "$repo/.ios/compile.sh" "$out"
fi
