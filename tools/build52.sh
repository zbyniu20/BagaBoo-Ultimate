#!/usr/bin/env bash
# Standalone Quest preview. No account data, keys, or network in this profile.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:?SDK 36}" "${GODOT_TEMPLATE:?Godot 4.8 release APK}" "${XR_AAR:?OpenXR 1.1.65}"
export PATH="$ANDROID_HOME/build-tools/36.1.0:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
mkdir -p build
work=$(mktemp -d "$PWD/build/deep52.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/game"
tar -C game --exclude=.godot --exclude=android --exclude=export_credentials.cfg -cf - . | tar -C "$work/game" -xf -
sed -i 's|^package/unique_name=.*|package/unique_name="com.zbyniu20.bagabooultimate.preview52"|;s|^version/code=.*|version/code=152|;s|^version/name=.*|version/name="52.0.0-preview.1"|' "$work/game/export_presets.cfg"
sed -i 's|^config/version=.*|config/version="52.0.0-preview.1"|' "$work/game/project.godot"
run() {
  godot --headless --path "$work/game" --xr-mode off "$@" 2>&1 | tee "$work/godot.log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL ' "$work/godot.log"; then exit 1; fi
}
# Initialize the editor home before the first import.
mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/BagaBoo Ultimate"
python3 tools/xr66.py "$work/game"
run --import
run --script "$PWD/tools/mix.gd"
run --import
run --script "$PWD/tests/deep52.gd"
bash tools/upgrade52.sh "$work/game"
run --export-release "Meta Quest" "$work/base.apk"
BBU_OFFLINE_PREVIEW=52 python3 tools/quest.py "$work/base.apk" "$XR_AAR" "$GODOT_TEMPLATE" "$work/xr.apk"
out=BagaBoo-Ultimate-Quest-152-offline-unsigned.apk
zipalign -P 16 4 "$work/xr.apk" "$work/$out"
zipalign -c -P 16 4 "$work/$out"
unzip -tq "$work/$out"
apkanalyzer manifest print "$work/$out" > "$work/manifest.xml"
aapt2 dump badging "$work/$out" > "$work/badging.txt"
python3 tests/android_artifact.py "$work/$out" --preview52
python3 tests/release_privacy.py "$work/$out" 1e538e04f37b9a01d99997cdcd6bf84d87f295a3
if apksigner verify "$work/$out" >/dev/null 2>&1; then echo 'Unexpected signature'; exit 1; fi
mv "$work/$out" build/
cp "$work/"{manifest.xml,badging.txt} build/
git rev-parse HEAD >build/revision.txt
(cd build && sha256sum "$out" | tee "$out.sha256")
