#!/usr/bin/env bash
# Assemble a disposable Godot project. Do not edit the desktop project in place.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:?Pass a new, empty project path}
mkdir "$dest"
tar -C Photorealistic/Game --exclude=.godot --exclude=export_credentials.cfg --exclude=android -cf - . | tar -C "$dest" -xf -
cp .apk/export_presets.cfg "$dest/"
cp .apk/touch.gd .apk/level_load.gd "$dest/Scripts/"
cp .apk/touch_test.gd "$dest/"
cp Photorealistic/QA/release/G_Corridor.png "$dest/Menu.png"
patch --batch --fuzz=0 -d "$dest" -p1 < .apk/mobile.patch
# Keep the high resolution originals in the repo, limit only GPU textures in the APK.
find "$dest/Materials" "$dest/Props" -name '*.import' -exec sed -i 's/^process\/size_limit=0$/process\/size_limit=512/' {} +
