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
emulator @phone -no-window -no-audio -no-snapshot -no-boot-anim -gpu swiftshader -no-metrics -memory 4096 -cores 2 >emulator.log 2>&1 &
vm=$!
cleanup() {
  if [[ "$?" != 0 ]]; then
    tail -25 emulator.log
    timeout 8 adb logcat -d | grep -Ei 'godot|diemdanh|fatal signal|FATAL EXCEPTION' | tail -65 || true
    timeout 8 adb exec-out screencap -p > frame-last.png || true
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
timeout 90 adb install "$apk"
app=com.dangminhtai.diemdanh.campus110
adb logcat -c
component=$(adb shell cmd package resolve-activity --brief "$app" | tail -1 | tr -d '\r')
timeout 50 adb shell am start -W -n "$component"
wait_for_log() {
  local deadline=$((SECONDS + $2))
  until (( SECONDS >= deadline )); do
    sleep 3
    timeout 6 adb shell pidof "$app" > /dev/null
    timeout 8 adb logcat -d -s godot:I > game.log
    if grep -E 'SCRIPT ERROR:|FATAL EXCEPTION' game.log; then return 1; fi
    if grep -F "$1" game.log; then return 0; fi
  done
  echo "No $1 within $2 s"
  return 1
}
wait_for_log DD_TITLE 120
sleep 4
adb exec-out screencap -p > frame-menu.png
adb shell input tap 146 323
wait_for_log DD_PLAY 420
sleep 6
adb exec-out screencap -p > frame-play.png
adb shell input tap 695 88
wait_for_log DD_ATLAS 60
sleep 4
adb exec-out screencap -p > frame-atlas.png
tail -55 game.log
