#!/usr/bin/env bash
# Standalone Quest 101 (offline). No account data, keys, or network in this profile.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:?SDK 36}" "${GODOT_TEMPLATE:?Godot 4.8 release APK}" "${XR_AAR:?OpenXR 1.1.65}"
export PATH="$ANDROID_HOME/build-tools/36.1.0:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
unset BBU_ITCH BBU_OFFLINE_PREVIEW
output=$(realpath -m "${1:?output APK}")
[[ ! -e "$output" ]] || exit 2
mkdir -p build
work=$(mktemp -d "$PWD/build/solo101.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/game"
tar -C game --exclude=.godot --exclude=android --exclude=export_credentials.cfg -cf - . | tar -C "$work/game" -xf -
run() {
  timeout 240 godot --headless --path "$work/game" --xr-mode off "$@" 2>&1 | tee "$work/godot.log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL ' "$work/godot.log"; then exit 1; fi
}
# Initialize the editor home before the first import.
mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/BagaBoo Ultimate"
python3 tools/xr66.py "$work/game"
run --import
run --script "$PWD/tools/mix.gd"
run --import
for suite in deep52 motion101 save29 arrival101 midnight101 mastery101 courier101 heist101; do run --script "$PWD/tests/$suite.gd";done
run --export-release "Meta Quest" "$work/base.apk"
python3 tools/quest.py "$work/base.apk" "$XR_AAR" "$GODOT_TEMPLATE" "$work/xr.apk"
out=BagaBoo-Ultimate-Quest-201-offline-unsigned.apk
zipalign -P 16 4 "$work/xr.apk" "$work/$out"
zipalign -c -P 16 4 "$work/$out"
unzip -tq "$work/$out"
apkanalyzer manifest print "$work/$out" > "$work/manifest.xml"
aapt2 dump badging "$work/$out" > "$work/badging.txt"
python3 tests/android_artifact.py "$work/$out"
python3 tests/release_privacy.py "$work/$out" HEAD
if apksigner verify "$work/$out" >/dev/null 2>&1; then echo 'Unexpected signature'; exit 1; fi
cp "$work/$out" "$output"
sha256sum "$output"
