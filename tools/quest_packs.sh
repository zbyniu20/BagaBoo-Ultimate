#!/usr/bin/env bash
# Package the Godot resources only. Temporary packs never include vendor configuration.
set -euo pipefail
umask 077
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export XDG_DATA_HOME="$work/data"
for name in "Meta Quest" "Quest ID" "Quest Online"; do
  dir="$work/$name"
  mkdir "$dir"
  cp -a game "$dir/game"
  PYTHONPATH=integrations/quest python3 - "$dir/game" "$name" <<'PY'
from prepare import *
game=Path(sys.argv[1])
if sys.argv[2]=="Meta Quest": sys.exit(0)
diag=sys.argv[2]==DIAG["profile"]
wire(game,diag)
(game/"export_presets.cfg").write_text(preset(False,diag))
PY
  if [[ ! -e "$dir/game/assets/station_bank.res" ]]; then godot --headless --path "$dir/game" --xr-mode off --script "$PWD/tools/mix.gd"; fi
  if [[ ! -d "$dir/game/.godot/imported" ]]; then godot --headless --path "$dir/game" --xr-mode off --import; fi
  if ! godot --headless --path "$dir/game" --xr-mode off --export-pack "$name" "$dir/resources.zip" >"$dir/export.log" 2>&1 || grep -Eq 'SCRIPT ERROR|^ERROR:' "$dir/export.log"; then
    tail -10 "$dir/export.log"
    exit 1
  fi
  python3 - "$dir/resources.zip" "$name" <<'PY'
import sys,zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    names=set(z.namelist())
    assert z.testzip() is None
    assert ("quest/entry.gdc" in names)==(sys.argv[2]!="Meta Quest")
    assert {"scripts/director.gdc","scripts/harbor_map.gdc","scripts/wire_apps.gdc","scripts/frequency_lock.gdc","scripts/monster_lab.gdc","scripts/ghost_lap.gdc","scripts/last_run.gdc"} <= names
    assert {"scripts/night_wire.gdc","scripts/night_screen.gdc","scripts/undertow.gdc"} <= names
    assert ("quest/convoy.gdc" in names)==(sys.argv[2]=="Quest Online")
    for module in ("arrival","signal_party","shift24","tour24","night24"):
        assert (f"quest/{module}.gdc" in names)==(sys.argv[2]=="Quest Online")
    assert not any(n.startswith(("tests/","tools/")) or "party23.gd" in n for n in names)
    assert ("quest/link.gdc" in names)==(sys.argv[2]=="Quest Online")
    assert not any(n.endswith(("quest.json","probe.txt",".aar",".so",".apk",".jks")) or "lab_access" in n for n in names)
    print("Resource pack PASS",sys.argv[2],len(names))
PY
done
