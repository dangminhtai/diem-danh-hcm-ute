#!/usr/bin/env bash
# Linux x86_64 with JDK 17+, Android SDK and build-tools installed.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:=${ANDROID_SDK_ROOT:-}}"
: "${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK}"
: "${JAVA_HOME:?Set JAVA_HOME to the JDK}"
tools=$(find "$ANDROID_HOME/build-tools" -name apksigner | sort -V | tail -1)
test -x "$tools" || { echo 'Android build-tools missing'; exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/data" XDG_CACHE_HOME="$work/cache"
templates="$XDG_DATA_HOME/godot/export_templates/4.8.stable"
mkdir -p "$templates" "$XDG_CONFIG_HOME/godot" dist
game="$work/Game"
bash .apk/stage.sh "$game"

download() {
  curl -fsSL --retry 3 -o "$work/$1" "https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_$1"
  echo "$2  $work/$1" | sha256sum -c -
}
download linux.x86_64.zip df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893
download export_templates.tpz b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78
unzip -q "$work/linux.x86_64.zip" -d "$work"
unzip -qj "$work/export_templates.tpz" templates/android_release.apk templates/android_debug.apk -d "$templates"
godot="$work/Godot_v4.8-stable_linux.x86_64"
chmod +x "$godot"
cat > "$XDG_CONFIG_HOME/godot/editor_settings-4.8.tres" <<SETTINGS
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
SETTINGS

run_game() {
  "$godot" --headless --path "$game" "$@" 2>&1 | tee "$work/godot.log"
  if grep -E 'SCRIPT ERROR:|^ERROR:' "$work/godot.log"; then exit 1; fi
}
run_game --import
for suite in storage navigation controls systems route resume cinema grounds; do
  run_game --fixed-fps 60 --quit-after 90000 -- "--qa=$suite"
  grep -E "QA: FINISH $suite PASSES [1-9][0-9]* FAILURES 0" "$work/godot.log"
done
for route in signed witness called; do
  run_game --fixed-fps 60 --quit-after 18000 --script "$PWD/Season2/continuity.gd" -- --qa=check "--$route"
  grep -F "CONTINUITY PASS" "$work/godot.log"
done
for suite in s2 s2walk s2audit s2touch; do
  run_game --fixed-fps 60 --quit-after 30000 -- "--qa=$suite"
  grep -E "S2 FINISH $suite TESTS [1-9][0-9]* FAILURES 0" "$work/godot.log"
done
run_game --script res://touch_test.gd
grep -F 'TOUCH PASS' "$work/godot.log"
rm -f "$game/touch_test.gd" "$game/touch_test.gd.uid"

# Preview key is temporary. Never publish a keystore with the build.
if [[ -z ${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-} ]]; then
  export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$work/preview.p12"
  export GODOT_ANDROID_KEYSTORE_RELEASE_USER=preview
  GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=$(openssl rand -hex 20)
  export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
  "$JAVA_HOME/bin/keytool" -genkeypair -storetype PKCS12 -alias preview -keyalg RSA -keysize 3072 \
    -validity 3650 -dname "CN=Diem Danh Android Preview" -keystore "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" \
    -storepass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
fi
apk="$work/DiemDanh-Android-arm64.apk"
run_game --export-release Android "$apk"
"$tools" verify --verbose --print-certs "$apk"
# Godot writes Vulkan uses-feature flags as strings. Legacy aapt badging expects
# integers there. Read the binary manifest with aapt2 and verify the actual ABI files.
"$(dirname "$tools")/aapt2" dump xmltree "$apk" --file AndroidManifest.xml > "$work/manifest"
grep -F 'package="com.dangminhtai.diemdanh.catruc123"' "$work/manifest"
grep -F 'android:versionName' "$work/manifest" | grep -F '"1.2.3"'
grep -E 'minSdkVersion|targetSdkVersion|android.hardware.vulkan|android:required' "$work/manifest"
unzip -Z1 "$apk" > "$work/entries"
grep -Fx 'lib/arm64-v8a/libgodot_android.so' "$work/entries"
test "$(awk -F/ '/^lib\// { print $2 }' "$work/entries" | sort -u)" = arm64-v8a
grep -F 'assets/project.binary' "$work/entries"
grep -F 'assets/Models/Campus.json' "$work/entries"
grep -F 'assets/Models/Grounds.json' "$work/entries"
grep -F 'assets/Models/Grounds.glb' "$work/entries"
grep -F 'assets/Scripts/haunting.gd' "$work/entries"
grep -F 'assets/Models/A11.json' "$work/entries"
grep -F 'assets/Scripts/touch.gd' "$work/entries"
grep -F 'assets/Models/Borrow.json' "$work/entries"
grep -F 'assets/Models/Borrow.glb' "$work/entries"
grep -F 'assets/Season2/PA/window.ogg' "$work/entries"
unzip -tq "$apk"
sha256sum "$apk"
cp "$apk" dist/
