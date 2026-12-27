#!/usr/bin/env bash
# Exercise the save format in an isolated desktop sandbox, never on a real profile.
set -euo pipefail
new_game=$(realpath "$1")
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export XDG_DATA_HOME="$work/data" BBU_UPGRADE_QA=temporary BBU_WAVE_QA=1
mkdir -p "$XDG_DATA_HOME/godot/app_userdata/BagaBoo Ultimate"
git archive 1e538e04f37b9a01d99997cdcd6bf84d87f295a3 game | tar -xf - -C "$work"
godot --headless --xr-mode off --path "$work/game" --import >"$work/import.log" 2>&1
godot --headless --xr-mode off --path "$work/game" --script "$PWD/tools/mix.gd"
check() {
  godot --headless --xr-mode off --path "$1" --script "$PWD/tests/upgrade.gd" -- "$2" "$3" 2>&1 | tee "$work/check.log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL ' "$work/check.log"; then exit 1; fi
}
check "$work/game" seed 20.0.0-alpha.1
check "$new_game" check 52.0.0-preview.1
