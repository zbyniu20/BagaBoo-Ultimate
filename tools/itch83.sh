#!/usr/bin/env bash
# Build an independent, unsigned, aligned candidate. No production key or upload.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:?SDK}" "${JAVA_HOME:?JDK}" "${GODOT_TEMPLATE:?android_release.apk}" "${XR_AAR:?OpenXR AAR}" "${BBU_RTC_ZIP:?WebRTC ZIP}"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/build-tools/36.1.0:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
export BBU_ITCH=83
out=$(realpath -m "$1")
[[ ! -e "$out" ]] || { echo "Use a fresh destination";exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/java" "$work/dex"
android="$ANDROID_HOME/platforms/android-36/android.jar"
javac --release 11 -classpath "$android" -d "$work/java" integrations/itch/android/SessionVault.java
d8 --min-api 29 --lib "$android" --output "$work/dex" "$work/java/game/bagaboo/itch/SessionVault.class"
python3 tools/itch82.py "$work/game" --rtc-zip "$BBU_RTC_ZIP"
python3 tools/xr66.py "$work/game"
run_engine() {
    godot --headless --path "$work/game" --xr-mode off "$@" 2>&1 | tee "$work/godot.log"
    if grep -Eq '^SCRIPT ERROR|^ERROR:|^FAIL ' "$work/godot.log"; then exit 1;fi
}
run_engine --import
run_engine --script "$PWD/tools/mix.gd"
run_engine --import
run_engine --export-release "Meta Quest" "$work/base.apk"
python3 tools/quest.py "$work/base.apk" "$XR_AAR" "$GODOT_TEMPLATE" "$work/xr.apk" "$work/dex/classes.dex"
zipalign -P 16 4 "$work/xr.apk" "$work/aligned.apk"
zipalign -c -P 16 4 "$work/aligned.apk"
apkanalyzer manifest print "$work/aligned.apk" >"$work/manifest.xml"
python3 tests/android_artifact.py "$work/aligned.apk" --itch83
cp "$work/aligned.apk" "$out"
sha256sum "$out"
