#!/usr/bin/env bash
# Run the same game package through the iOS Simulator framework slice.
set -euo pipefail
out=$(cd "${1:?Pass the Xcode artifact directory}" && pwd)
work=$(mktemp -d)
udid=""
cleanup() {
  if [[ -n "$udid" ]]; then xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true; fi
  rm -rf "$work"
}
trap cleanup EXIT
ditto -x -k "$out/DiemDanh-Xcode.zip" "$work"
cd "$work/Xcode"
# The 4.8 release simulator archive contains x86_64 Godot objects but only
# arm64 AccessKit objects. Rebuild AccessKit 0.23.1 from Godot's pinned source
# for Simulator only. Do not modify the downloadable Xcode or device build.
arch=$(uname -m)
lipo DiemDanh.xcframework/*-simulator/libgodot.a -info
if ! lipo AccessKit.xcframework/*-simulator/libaccesskit.a -verify_arch "$arch"; then
  [[ "$arch" == x86_64 ]]
  src="$work/accesskit-c"
  rev=8b6ed37c20ed4c59390e253407983333053662ba
  git init -q "$src"
  git -C "$src" fetch -q --depth=1 https://github.com/AccessKit/accesskit-c.git "$rev"
  git -C "$src" checkout -q --detach "$rev"
  (
    cd "$src"
    rustup target add x86_64-apple-ios --toolchain stable
    IPHONEOS_DEPLOYMENT_TARGET=15.0 cargo +stable build --release --locked --target x86_64-apple-ios --lib
  )
  mv AccessKit.xcframework "$work/original.xcframework"
  xcodebuild -create-xcframework \
    -library "$work/original.xcframework/ios-arm64/libaccesskit.a" \
    -library "$src/target/x86_64-apple-ios/release/libaccesskit.a" \
    -output "$PWD/AccessKit.xcframework"
fi
xcodebuild -quiet -project DiemDanh.xcodeproj -scheme DiemDanh \
  -configuration Release -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$work/build" ARCHS="$arch" CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build
app="$work/build/Build/Products/Release-iphonesimulator/DiemDanh.app"
ditto -c -k --keepParent "$app" "$out/DiemDanh-Simulator.zip"
xcrun simctl list devices available -j > "$work/devices.json"
udid=$(python3 - "$work/devices.json" <<'PY'
import json, sys
devices = json.load(open(sys.argv[1]))["devices"]
for sdk in sorted(devices, reverse=True):
    for d in devices[sdk]:
        if "iOS-" in sdk and d["name"].startswith("iPhone") and d["isAvailable"]:
            print(sdk, d["name"], file=sys.stderr)
            print(d["udid"])
            sys.exit(0)
sys.exit("No available iPhone runtime")
PY
)
xcrun simctl bootstatus "$udid" -b
xcrun simctl install "$udid" "$app"
xcrun simctl launch --console "$udid" com.dangminhtai.diemdanh > "$work/game.log" 2>&1 &
pid=$!
for n in {1..45}; do
  if grep -q DD_TITLE "$work/game.log"; then break; fi
  if ! kill -0 "$pid" 2>/dev/null; then break; fi
  sleep 1
done
sleep 3
if ! grep -q DD_TITLE "$work/game.log"; then
  xcrun simctl spawn "$udid" log show --last 1m --style compact --predicate 'process == "DiemDanh"' >> "$work/game.log" || true
fi
head -25 "$work/game.log"
tail -35 "$work/game.log"
xcrun simctl io "$udid" screenshot "$out/Title.png"
kill -0 "$pid"
grep DD_TITLE "$work/game.log"
if grep -q 'SCRIPT ERROR:' "$work/game.log"; then exit 1; fi
