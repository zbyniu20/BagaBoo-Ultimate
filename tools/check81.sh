#!/usr/bin/env bash
# Run the stage 80 and 81 checks against a disposable copy. No export or device needed.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -a game "$work/game"
export XDG_DATA_HOME="$work/data"
run_test() {
    local rc=0
    timeout 180 godot --headless --path "$work/game" --xr-mode off "$@" >"$work/log" 2>&1 || rc=$?
    if ((rc)) || grep -Eq '^SCRIPT ERROR|^ERROR:|^FAIL ' "$work/log"; then
        tail -40 "$work/log"
        exit 1
    fi
    tail -1 "$work/log"
}
if [ ! -e "$work/game/assets/station_bank.res" ]; then run_test --script "$PWD/tools/mix.gd"; fi
run_test --import
for suite in charts80 voyage80 arena80 loops80 input80 play80 city81 variety81; do
    run_test --script "$PWD/tests/$suite.gd"
done
PYTHONPATH=integrations/quest python3 -c 'from prepare import wire, Path, sys; wire(Path(sys.argv[1]))' "$work/game"
run_test --script "$PWD/tests/quest/waves80.gd"
