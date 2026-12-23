#!/usr/bin/env bash
# Compare a locally available, trusted 2.1, 3.0, 3.1, 7.0, 7.1 or 13.0 package with this installation candidate.
set -euo pipefail
umask 077
old=${1:?previous local APK}
new=${2:?current local APK}
old_version=${3:?2.1.0-alpha.1, 3.0.0-alpha.1, 3.1.0-alpha.1, 7.0.0-alpha.1, 7.1.0-alpha.1 or 13.0.0-alpha.1}
case "$old_version" in
  2.1.0-alpha.1) export BBU_WAVE_QA=0 ;;
  3.0.0-alpha.1|3.1.0-alpha.1|7.0.0-alpha.1|7.1.0-alpha.1|13.0.0-alpha.1) export BBU_WAVE_QA=1 ;;
  *) exit 2 ;;
esac
export BBU_PREVIOUS="$old_version"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export XDG_DATA_HOME="$work/data" BBU_UPGRADE_QA=temporary
mkdir -p "$XDG_DATA_HOME"
probe() {
    unzip -q "$1" 'assets/*' -d "$work/$2"
    timeout 60 godot --headless --path "$work/$2/assets" --xr-mode off --script "$PWD/tests/upgrade.gd" -- "$2" "$3" 2>&1 | tee "$work/$2.log"
    if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL |leaked at exit' "$work/$2.log"; then exit 1; fi
}
probe "$old" seed "$old_version"
probe "$new" check 20.0.0-alpha.1
