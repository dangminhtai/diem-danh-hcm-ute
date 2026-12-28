#!/usr/bin/env bash
# Compile an exported Godot project without access to private Apple credentials.
set -euo pipefail
out=$(cd "${1:?Pass the folder containing DiemDanh-Xcode.zip}" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
ditto -x -k "$out/DiemDanh-Xcode.zip" "$work"
cd "$work/Xcode"
xcodebuild -version
xcodebuild -list -project DiemDanh.xcodeproj
xcodebuild -quiet -project DiemDanh.xcodeproj -scheme DiemDanh \
  -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath "$work/build" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  DEVELOPMENT_TEAM= build
app="$work/build/Build/Products/Release-iphoneos/DiemDanh.app"
test -s "$app/DiemDanh.pck"
lipo "$app/DiemDanh" -verify_arch arm64
xcrun vtool -show-build "$app/DiemDanh"
python3 - "$app/Info.plist" <<'PY'
import plistlib, sys
with open(sys.argv[1], "rb") as f:
    p = plistlib.load(f)
for key in ("CFBundleIdentifier","CFBundleDisplayName","MinimumOSVersion","UIDeviceFamily","UIRequiredDeviceCapabilities","UISupportedInterfaceOrientations"):
    print(key, p.get(key))
assert p["CFBundleIdentifier"] == "com.dangminhtai.diemdanh"
assert p["MinimumOSVersion"] in ("15.0", "15.0.0")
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
python3 - <<'PY'
import zipfile
with zipfile.ZipFile('DiemDanh-unsigned.ipa') as z:
    for name in ('DiemDanh','DiemDanh.pck','Info.plist'):
        entry = z.getinfo('Payload/DiemDanh.app/'+name)
        print(name, entry.file_size)
        assert entry.file_size > 0
PY
shasum -a 256 DiemDanh-unsigned.ipa DiemDanh-Xcode.zip | tee SHA256SUMS.txt
