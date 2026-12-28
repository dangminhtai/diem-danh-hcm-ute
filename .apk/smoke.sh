#!/usr/bin/env bash
# Install the actual release APK on a clean ARM64-capable Android 14 AVD.
set -euo pipefail
apk=${1:?Path to APK}
export PATH="$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
export ANDROID_USER_HOME="$HOME/.android" ANDROID_AVD_HOME="$HOME/.android/avd"
mkdir -p "$ANDROID_AVD_HOME"
image='system-images;android-34;google_apis;x86_64'
timeout 240 sdkmanager --install 'emulator' "$image" > sdk.log
timeout 30 avdmanager create avd -n phone -k "$image" --device pixel_5 <<< no
if [[ ! -f "$ANDROID_AVD_HOME/phone.ini" ]]; then
  ini=$(find "$HOME" "$RUNNER_TEMP" -name phone.ini -print -quit)
  test -n "$ini"
  export ANDROID_AVD_HOME="$(dirname "$ini")"
fi
if [[ ! -w /dev/kvm ]]; then sudo setfacl -m u:"$(id -un)":rw /dev/kvm; fi
emulator @phone -no-window -no-audio -no-snapshot -no-boot-anim -gpu swangle -no-metrics -memory 4096 -cores 2 >emulator.log 2>&1 &
vm=$!
cleanup() {
  if [[ "$?" != 0 ]]; then
    tail -25 emulator.log
    timeout 8 adb logcat -d > android-logcat.log || true
    tail -100 android-logcat.log || true
    timeout 8 adb exec-out screencap -p > frame-last.png || true
    timeout 10 adb shell uiautomator dump /sdcard/last.xml > /dev/null && adb shell cat /sdcard/last.xml || true
  fi
  timeout 8 adb emu kill || true
}
trap cleanup EXIT
adb start-server
for i in {1..85}; do
  kill -0 "$vm"
  if timeout 5 adb shell getprop sys.boot_completed 2>/dev/null | grep -q 1; then break; fi
  sleep 2
done
adb shell getprop sys.boot_completed | grep -q 1
adb shell getprop ro.product.cpu.abilist
adb shell input keyevent 82
adb shell wm size 540x960
adb shell wm density 240
# Match the game's landscape orientation before its rendering surface is created.
# Rotating during native engine initialization recreates the Activity and quits Godot.
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1
adb shell wm user-rotation lock 1
adb shell wm fixed-to-user-rotation enabled
sleep 5
# An unused AVD can consume the first tap in the system fullscreen tutorial.
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell svc power stayon true
timeout 90 adb install "$apk"
app=$(sed -n 's/^package\/unique_name="\(.*\)"$/\1/p' .apk/export_presets.cfg)
test -n "$app"
adb logcat -c
component=$(adb shell cmd package resolve-activity --brief "$app" | tail -1 | tr -d '\r')
wait_for_log() {
  local deadline=$((SECONDS + $2))
  until (( SECONDS >= deadline )); do
    sleep 3
    timeout 8 adb logcat -d -s godot:I > game.log
    if ! timeout 6 adb shell pidof "$app" > /dev/null; then
      echo "Game process exited while waiting for $1"
      return 1
    fi
    if grep -E 'SCRIPT ERROR:|FATAL EXCEPTION' game.log; then return 1; fi
    if grep -F "$1" game.log; then return 0; fi
  done
  echo "No $1 within $2 s"
  return 1
}
# Android can recreate the Activity during the first launch on a cold AVD.
# Godot terminates that engine instance before a script or a title frame runs.
# Retry only this observed native initialization failure, retaining its full log.
start_game() {
  local attempt
  for attempt in 1 2 3; do
    timeout 8 adb shell am force-stop "$app" || return 1
    sleep 3
    adb logcat -c || return 1
    timeout 50 adb shell am start -W -n "$component" || return 1
    if wait_for_log DD_TITLE 120; then return 0; fi
    timeout 8 adb logcat -d > "startup-$attempt.log" || return 1
    if grep -E 'SCRIPT ERROR:|FATAL EXCEPTION|Fatal signal' "startup-$attempt.log"; then return 1; fi
    if grep -F 'DD_TITLE' game.log; then return 1; fi
    if ! grep -F 'Destroying GodotActivity' "startup-$attempt.log" ||
       ! grep -F 'Force quitting Godot instance' "startup-$attempt.log" ||
       ! grep -F '!_start_success' "startup-$attempt.log"; then
      echo "Startup failed without the known Activity recreation signature."
      return 1
    fi
    echo "Cold AVD recreated the Activity before engine start (attempt $attempt)."
    if (( attempt == 3 )); then return 1; fi
    sleep 8
  done
  return 1
}
start_game
sleep 4
# At 960x540 the Android 14 "Got it" button is at (667,303). This point
# is outside every game menu item if the tutorial was already dismissed.
adb shell input tap 667 303
sleep 2
adb exec-out screencap -p > frame-menu.png
for attempt in 1 2 3; do
  adb shell input tap 146 323
  if wait_for_log DD_LOAD 12; then break; fi
  adb exec-out screencap -p > "frame-retry-$attempt.png"
  adb shell input tap 667 303
  sleep 2
done
grep -F DD_LOAD game.log
wait_for_log DD_ASSET 120
wait_for_log DD_PLAY 300
# Software rendering can take several frames to compile the first scene.
# Capture the courtyard before opening the map, after the fade from black.
for i in {1..15}; do
  sleep 6
  adb shell pidof "$app" > /dev/null
  adb exec-out screencap > view.raw
  if python3 - <<'CHECK'
import struct
from pathlib import Path

raw = Path("view.raw").read_bytes()
width, height, fmt = struct.unpack_from("<III", raw)
assert width == 960 and height == 540 and fmt in (1, 2, 5), (width, height, fmt)
pixels = raw[-width * height * 4:]
# Sample two strips away from text, joystick, menus and the aim dot.
colors = set()
for y in range(135, 252, 3):
    for x in (*range(55, 395, 3), *range(570, 880, 3)):
        i = 4 * (y * width + x)
        colors.add(tuple(c // 8 for c in pixels[i:i+3]))
print("3D scene color bins:", len(colors))
raise SystemExit(0 if len(colors) >= 12 else 1)
CHECK
  then
    adb exec-out screencap -p > frame-play.png
    break
  fi
done
test -s frame-play.png
for attempt in 1 2 3; do
  adb shell input tap 695 88
  if wait_for_log DD_ATLAS 18; then break; fi
done
grep -F DD_ATLAS game.log
sleep 4
adb exec-out screencap -p > frame-atlas.png
adb logcat -d -s godot:I > game.log
tail -55 game.log
# A live HUD does not mean the 3D shader linked successfully.
if grep -E 'E godot +: ERROR:|SCRIPT ERROR:|FATAL EXCEPTION|Program linking failed' game.log; then
  exit 1
fi
