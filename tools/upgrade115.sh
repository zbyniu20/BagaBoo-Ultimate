#!/usr/bin/env bash
# Usage: bash tools/upgrade115.sh /old/game /new/game 101.0.0-alpha.1
# Both trees should have been imported separately. No export.
set -eu
test "$#" -eq 3
case "$3" in 101.0.0-alpha.1|101.0.0-test.1) ;; *) exit 2 ;; esac
script="$(cd "$(dirname "$0")/.." && pwd)/tests/upgrade.gd"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
export XDG_DATA_HOME="$tmp" BBU_UPGRADE_QA=temporary BBU_WAVE_QA=1
godot --headless --path "$1" --xr-mode off --script "$script" -- seed "$3"
new_version="$3"
if [ "$3" = 101.0.0-test.1 ] && grep -qx 'config/version="166.0.0-test.1"' "$2/project.godot"; then
  new_version=166.0.0-test.1
fi
godot --headless --path "$2" --xr-mode off --script "$script" -- check "$new_version"
