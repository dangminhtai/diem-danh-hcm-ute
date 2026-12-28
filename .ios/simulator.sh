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
xcodebuild -quiet -project DiemDanh.xcodeproj -scheme DiemDanh \
  -configuration Release -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$work/build" ARCHS="$(uname -m)" CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build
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
tail -60 "$work/game.log"
xcrun simctl io "$udid" screenshot "$out/Title.png"
kill -0 "$pid"
grep DD_TITLE "$work/game.log"
if grep -q 'SCRIPT ERROR:' "$work/game.log"; then exit 1; fi
