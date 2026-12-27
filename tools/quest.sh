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
mkdir "$work/game"
tar -C game --exclude=.godot --exclude=android --exclude=export_credentials.cfg -cf - . | tar -C "$work/game" -xf -
python3 tools/xr66.py "$work/game"
godot --headless --path "$work/game" --xr-mode off --import
godot --headless --path "$work/game" --xr-mode off --script "$PWD/tools/mix.gd"
godot --headless --path "$work/game" --xr-mode off --import
for test in games22 port22 decisions22 undertow22 night_wire vault metro rites pier harbor_xr quay signal safety age_paths playground pocket whisper gorilla first_install expansion coast ultimate continuity check grapple haunt routes arcade session journey tide driving progression editor headset discovery lights languages; do
  timeout 180 godot --headless --path "$work/game" --xr-mode off --script "$PWD/tests/$test.gd" 2>&1 | tee "$work/$test.log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL ' "$work/$test.log"; then exit 1; fi
done
godot --headless --path "$work/game" --xr-mode off --export-release "Meta Quest" "$work/base.apk"
python3 tools/quest.py "$work/base.apk" "$XR_AAR" "$GODOT_TEMPLATE" "$work/xr.apk"
zipalign -P 16 4 "$work/xr.apk" "$work/aligned.apk"
apksigner sign --ks "$QUEST_KEY" --ks-key-alias "$QUEST_ALIAS" --ks-pass "file:$QUEST_PASSWORD_FILE" \
  --v2-signing-enabled true --v3-signing-enabled true --v4-signing-enabled false --out "$out" "$work/aligned.apk"
apksigner verify --verbose --print-certs "$out"
apksigner verify --min-sdk-version 24 --verbose "$out" > "$work/schemes.txt"
grep -q 'v2 scheme.*true' "$work/schemes.txt"
grep -q 'v3 scheme.*true' "$work/schemes.txt"
zipalign -c -P 16 4 "$out"
unzip -tq "$out"
aapt2 dump badging "$out" > "$work/badging.txt"
"$ANDROID_HOME/cmdline-tools/latest/bin/apkanalyzer" manifest print "$out" > "$work/manifest.xml"
for item in com.oculus.intent.category.VR android.hardware.vr.headtracking 'quest3|quest3s' org.khronos.openxr.permission.OPENXR; do
  grep -Fq "$item" "$work/manifest.xml"
done
grep -Fq "native-code: 'arm64-v8a'" "$work/badging.txt"
unzip -Z1 "$out" > "$work/assets.txt"
for item in i18n/interface.txt i18n/journey.txt i18n/stories.txt scripts/locale_book.gdc station_bank.res libopenxr_loader.so libgodot_android.so keeper.glb- bell.scn openxr_action_map.res scripts/bell.gdc station.scn scripts/director.gdc scripts/voice.gdc scripts/room.gdc scripts/tide.gdc scripts/arcade.gdc scripts/relics.gdc scripts/wardrobe.gdc scripts/kit.gdc scripts/transmission.gdc scripts/grapple.gdc scripts/haunt.gdc scripts/terminal.gdc scripts/flight_check.gdc scripts/harbour_view.gdc scripts/reels.gdc scripts/apparition.gdc scripts/scenery.gdc scripts/lanterns.gdc scripts/bookmark.gdc scripts/strand.gdc scripts/coast.gdc scripts/craft.gdc scripts/blackout.gdc scripts/frequency.gdc patina.png- gorilla.glb- operator_lite.glb- scripts/coat.gdshader scripts/playground.gdc scripts/whisper.gdc scripts/pocket.gdc scripts/loft.gdc scripts/street.gdc scripts/commute.gdc scripts/watch.gdc scripts/ritual.gdc scripts/throws.gdc scripts/skyline.gdc scripts/night_wire.gdc scripts/night_screen.gdc scripts/undertow.gdc; do
  grep -Fq "$item" "$work/assets.txt"
done
python3 tests/android_artifact.py "$out"
python3 tests/release_privacy.py "$out" HEAD
sha256sum "$out"
