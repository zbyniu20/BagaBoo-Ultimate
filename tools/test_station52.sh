#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
for test in seats roster voice; do
  g++ -std=c++17 "tests/quest/$test.cpp" -o "$stage/$test"
  "$stage/$test"
done
g++ -DBAGA_STATION30=1 -std=c++17 tests/quest/roster.cpp -o "$stage/large"
"$stage/large"
cp -R game "$stage/"
python3 - "$stage/game" <<'PYWIRE'
import sys
from pathlib import Path
sys.path.insert(0,"integrations/quest")
from prepare import wire
wire(Path(sys.argv[1]))
PYWIRE
run_station() {
  timeout 120 godot --headless --path "$stage/game" --xr-mode off --script "$PWD/tests/quest/$1.gd" 2>&1 | tee "$stage/out"
  if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL ' "$stage/out"; then exit 1; fi
}
godot --headless --path "$stage/game" --xr-mode off --import >"$stage/import.log" 2>&1
for test in party_policy field26 heist35; do run_station "$test"; done
sed -i 's/const STATION_SEATS:=6/const STATION_SEATS:=30/' "$stage/game/quest/signal_party.gd"
godot --headless --path "$stage/game" --xr-mode off --check-only --script res://quest/entry.gd
run_station station52
