#!/usr/bin/env bash
# No Android export, remote credential check, network service or device is needed.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export XDG_DATA_HOME="$work/data"
project="$work/game"
python3 tools/itch82.py "$work/game"
python3 -B tests/itch_profile82.py "$work/game"
python3 tests/languages.py
run_test() {
    local rc=0
    timeout 160 godot --headless --path "${project:-$work/game}" --xr-mode off "$@" >"$work/log" 2>&1 || rc=$?
    if ((rc)) || grep -Eq '^SCRIPT ERROR|^ERROR:|^FAIL |leaked at exit' "$work/log"; then
        tail -40 "$work/log"
        exit 1
    fi
    tail -1 "$work/log"
}
run_test --import
run_test --script "$PWD/tools/mix.gd"
run_test --import
for suite in guards84 room82 itch82 speech83 motion101 arrival101 mastery101 midnight101 reader101 courier101 heist101 legible101 variety81 city81 arena80 loops80 play80 pass100; do
    run_test --script "$PWD/tests/$suite.gd"
done
bash tests/return101.sh "$work/game"
mkdir -p "$work/demo/itch"
printf "[application]\nconfig/name=\"Identity82\"\n" >"$work/demo/project.godot"
cp "$work/game/itch/"{room,signal82,account,proof,vault83}.gd "$work/demo/itch/"
cp tests/fixture82.gd "$work/demo/fixture.gd"
sed -i 's@^const PUBLIC_KEY=.*@const PUBLIC_KEY=preload("res://fixture.gd").PUBLIC_KEY@' "$work/demo/itch/proof.gd"
project="$work/demo" run_test --script "$PWD/tests/identity82.gd"
echo 'ITCH82 source checks passed'
