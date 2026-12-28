#!/usr/bin/env bash
# Run the same game package through the iOS Simulator framework slice.
set -euo pipefail
script_dir=$(cd "$(dirname "$0")" && pwd)
out=$(cd "${1:?Pass the Xcode artifact directory}" && pwd)
work=$(mktemp -d)
udid=""
cleanup() {
  if [[ -n "$udid" ]]; then xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true; fi
  rm -rf "$work"
}
trap cleanup EXIT
# Prefer a smaller display on the oldest installed iOS runtime. Give a cold
# Simulator time to finish its first boot while building the app.
xcrun simctl list devices available -j > "$work/devices.json"
udid=$(python3 - "$work/devices.json" <<'PY'
import json, sys
devices = json.load(open(sys.argv[1]))["devices"]
for sdk in sorted(devices):
    for d in sorted(devices[sdk], key=lambda d: not d["name"].startswith("iPhone SE")):
        if "iOS-" in sdk and d["name"].startswith("iPhone") and d["isAvailable"]:
            print(sdk, d["name"], file=sys.stderr)
            print(d["udid"])
            sys.exit(0)
sys.exit("No available iPhone runtime")
PY
)
xcrun simctl bootstatus "$udid" -b > "$work/boot.log" 2>&1 &
boot=$!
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
if ! wait "$boot"; then tail -20 "$work/boot.log"; exit 1; fi
tail -4 "$work/boot.log"
bundle=com.dangminhtai.diemdanh
xcrun swiftc "$script_dir/check_title.swift" -o "$work/check-title"
xcrun simctl install "$udid" "$app"
container=$(xcrun simctl get_app_container "$udid" "$bundle" data)
log="$container/Documents/startup.log"
# simctl may be waiting on first-launch system services before Godot starts.
# Require a positive marker from the running app before saving a title capture.
for attempt in 1 2; do
  echo "Starting iPhone test $attempt"
  rm -f "$log"
  SIMCTL_CHILD_NSUnbufferedIO=YES xcrun simctl launch --console "$udid" "$bundle" \
    --log-file "$log" > "$work/console.log" 2>&1 &
  pid=$!
  for n in {1..120}; do
    if ! kill -0 "$pid" 2>/dev/null; then break; fi
    if grep -q DD_TITLE "$work/console.log" || { [[ -f "$log" ]] && grep -q DD_TITLE "$log"; }; then break; fi
    sleep 2
  done
  sleep 8
  cp "$work/console.log" "$work/game.log"
  if [[ -f "$log" ]]; then cat "$log" >> "$work/game.log"; fi
  tail -50 "$work/game.log"
  if grep -q 'SCRIPT ERROR:' "$work/game.log"; then exit 1; fi
  if kill -0 "$pid" 2>/dev/null && grep DD_TITLE "$work/game.log"; then
    for frame in {1..12}; do
      sleep 10
      if ! kill -0 "$pid" 2>/dev/null; then break; fi
      xcrun simctl io "$udid" screenshot "$work/screen.png"
      if "$work/check-title" "$work/screen.png"; then
        if grep -q 'SCRIPT ERROR:' "$work/console.log"; then exit 1; fi
        cp "$work/screen.png" "$out/Title.png"
        exit 0
      fi
    done
  fi
  xcrun simctl io "$udid" screenshot "$out/Attempt-$attempt.png" || true
  xcrun simctl terminate "$udid" "$bundle" || true
  wait "$pid" || true
done
xcrun simctl spawn "$udid" log show --last 3m --style compact --predicate 'process == "DiemDanh" OR eventMessage CONTAINS[c] "com.dangminhtai.diemdanh"' | tail -40 || true
exit 1