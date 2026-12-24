#!/usr/bin/env bash
# Run from the repository root with the signed local APK as the only argument.
# Sequential runs avoid mixing 30-process loads with Android builds or one another.
set -euo pipefail
umask 077
apk=${1:?signed APK}
mkdir -p build
work=$(mktemp -d "$PWD/build/check.XXXXXXXX")
echo "Validation directory $work"
unzip -q "$apk" 'assets/*' -d "$work"
for test in crossing pairs27 order27 scenes27 map27 motion_body games22 port22 decisions22 undertow22 night_wire vault metro rites pier harbor_xr quay signal safety age_paths playground pocket whisper gorilla first_install expansion coast ultimate continuity collection check grapple haunt routes arcade session journey tide driving progression editor headset discovery lights languages action_map; do
  echo "Packaged assets / $test"
  timeout 180 godot --headless --path "$work/assets" --xr-mode off --script "$PWD/tests/$test.gd" 2>&1 | tee "$work/$test.log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL |leaked at exit' "$work/$test.log"; then exit 1; fi
done
python3 tests/languages.py
python3 tests/usb.py
for test in safety vault vault_recovery shelter workshop stream social blackout coast privacy isolation invites port raid night reconnect tls cup network; do
  echo "Server / $test"
  timeout 180 python3 "tests/$test.py" 2>&1 | tee "$work/$test.log"
done
for run in '2 vault_peer.gd' '2 social_peer.gd' '2 blackout_peer.gd' '2 invite_peer.gd' '2 city_peer.gd' '2 cup_peer.gd' '30 social_peer.gd' '30 blackout_peer.gd' '30 full_peer.gd' '30 traffic.gd'; do
  read -r count scenario <<< "$run"
  echo "Full sessions / $run"
  if command -v pulseaudio >/dev/null && command -v pactl >/dev/null; then
    timeout 180 bash tools/quest_traffic.sh "$work/assets" "$scenario" "$count" 2>&1 | tee "$work/$count-$scenario.log"
  else
    echo "Using ALSA null output for $scenario"
    STATION_QA_ASSETS="$work/assets" timeout 180 python3 tests/full_session.py "$count" "$scenario" 2>&1 | tee "$work/$count-$scenario.log"
  fi
done
timeout 240 godot --headless --path "$work/assets" --xr-mode off --script "$PWD/tests/endurance.gd" -- 120 2>&1 | tee "$work/endurance.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL |leaked at exit' "$work/endurance.log"; then exit 1; fi
echo "Candidate checks passed"
