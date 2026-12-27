#!/usr/bin/env bash
# Produce an Xcode project and an unsigned device build. No signing credentials used.
set -euo pipefail
cd "$(dirname "$0")/.."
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
case "$(uname -m)" in
  arm64) hash=dfeed8673bc0795672fd895cec7ec0b0a7fe11185b1bff75cfe9883af6f1868a ;;
  x86_64) hash=257f25b6b488a922db01ada7bb417284d77b8655cde27bb7f52a2835db39fdde ;;
  *) exit 1 ;;
esac
editor="macos.$(uname -m).zip"
download "$editor" "$hash"
ditto -x -k "$work/$editor" "$work"
godot="$work/Godot.app/Contents/MacOS/Godot"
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
sed -i '' 's/UNASSIGNED/""/g' DiemDanh.xcodeproj/project.pbxproj
find . -name '*.xcframework' -print
find . -name '*simulator*' -type d | head -20
xcodebuild -version
xcodebuild -list -project DiemDanh.xcodeproj
ditto -c -k --keepParent "$xcode" "$out/DiemDanh-Xcode.zip"
xcodebuild -quiet -project DiemDanh.xcodeproj -scheme DiemDanh \
  -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath "$work/build" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  DEVELOPMENT_TEAM= build
app="$work/build/Build/Products/Release-iphoneos/DiemDanh.app"
test -s "$app/DiemDanh.pck"
lipo -verify_arch arm64 "$app/DiemDanh"
xcrun vtool -show-build "$app/DiemDanh"
python3 - "$app/Info.plist" <<'PY'
import plistlib, sys
with open(sys.argv[1], "rb") as f:
    p = plistlib.load(f)
for key in ("CFBundleIdentifier","CFBundleDisplayName","MinimumOSVersion","UIDeviceFamily","UIRequiredDeviceCapabilities","UISupportedInterfaceOrientations"):
    print(key, p.get(key))
assert p["CFBundleIdentifier"] == "com.dangminhtai.diemdanh"
assert p["MinimumOSVersion"] == "15.0"
assert set(p["UIDeviceFamily"]) == {1,2}
assert "iphone-ipad-minimum-performance-a12" not in p.get("UIRequiredDeviceCapabilities", [])
assert {"UIInterfaceOrientationLandscapeLeft","UIInterfaceOrientationLandscapeRight"}.issubset(p["UISupportedInterfaceOrientations"])
PY
cd "$work"
mkdir Payload
ditto "$app" Payload/DiemDanh.app
ditto -c -k --keepParent Payload "$out/DiemDanh-unsigned.ipa"
cd "$out"
unzip -tq DiemDanh-unsigned.ipa
shasum -a 256 DiemDanh-unsigned.ipa DiemDanh-Xcode.zip | tee SHA256SUMS.txt
