#!/bin/bash
# Test an older exported source snapshot and the candidate on the same temporary profile.
set -euo pipefail
old=$(realpath "${1:?old imported project}")
new=$(realpath "${2:?new imported project}")
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export XDG_DATA_HOME="$work/data" BBU_UPGRADE_QA=temporary BBU_WAVE_QA=1
mkdir -p "$XDG_DATA_HOME/godot/app_userdata/BagaBoo Ultimate"
probe() {
    timeout 90 godot --headless --path "$1" --xr-mode off --script "$PWD/tests/upgrade.gd" -- "$2" "$3" 2>&1 |tee "$work/probe"
    if grep -Eq '^ERROR:|^SCRIPT ERROR|^FAIL |leaked at exit' "$work/probe"; then exit 1;fi
}
probe "$old" seed 20.0.0-alpha.1
probe "$new" check 101.0.0-alpha.1
