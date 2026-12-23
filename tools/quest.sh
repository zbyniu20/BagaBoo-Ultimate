#!/usr/bin/env bash
# Linux. Call from the root, with the key and password file outside the repository.
set -euo pipefail
umask 077
: "${ANDROID_HOME:?Android SDK}" "${GODOT_TEMPLATE:?Godot 4.8 android_release.apk}"
: "${XR_AAR:?OpenXR 1.1.65 AAR}" "${QUEST_KEY:?keystore path}" "${QUEST_ALIAS:?key alias}" "${QUEST_PASSWORD_FILE:?password file}"
export PATH="$ANDROID_HOME/build-tools/36.1.0:$PATH"
mkdir -p build
work=$(mktemp -d "$PWD/build/quest.XXXXXXXX")
out="$work/BagaBoo-Ultimate-Quest.apk"
godot --headless --path game --xr-mode off --import
godot --headless --path game --xr-mode off --script "$PWD/tests/check.gd"
godot --headless --path game --xr-mode off --export-release "Meta Quest" "$work/base.apk"
python3 tools/quest.py "$work/base.apk" "$XR_AAR" "$GODOT_TEMPLATE" "$work/xr.apk"
zipalign -P 16 4 "$work/xr.apk" "$work/aligned.apk"
apksigner sign --ks "$QUEST_KEY" --ks-key-alias "$QUEST_ALIAS" --ks-pass "file:$QUEST_PASSWORD_FILE" \
  --v2-signing-enabled true --v3-signing-enabled true --v4-signing-enabled false --out "$out" "$work/aligned.apk"
apksigner verify --verbose --print-certs "$out"
apksigner verify --min-sdk-version 24 --verbose "$out" > "$work/schemes.txt"
grep -q 'v2 scheme.*true' "$work/schemes.txt"
zipalign -c -P 16 4 "$out"
unzip -tq "$out"
aapt2 dump badging "$out" > "$work/badging.txt"
"$ANDROID_HOME/cmdline-tools/latest/bin/apkanalyzer" manifest print "$out" > "$work/manifest.xml"
for item in com.oculus.intent.category.VR android.hardware.vr.headtracking 'quest3|quest3s' org.khronos.openxr.permission.OPENXR; do
  grep -Fq "$item" "$work/manifest.xml"
done
grep -Fq "native-code: 'arm64-v8a'" "$work/badging.txt"
unzip -Z1 "$out" > "$work/assets.txt"
for item in libopenxr_loader.so libgodot_android.so keeper.glb- bell.scn openxr_action_map.res scripts/bell.gdc; do
  grep -Fq "$item" "$work/assets.txt"
done
sha256sum "$out"
