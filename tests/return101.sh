#!/usr/bin/env bash
# Run with the pre-imported itch staging game as sole argument.
set -euo pipefail
stage="$(realpath "${1:?expected path to itch game}")"
test -f "$stage/itch/room.gd"
testfile="$(dirname "$(realpath "$0")")/return101.gd"
temp="$(mktemp -d)"
port=$((31000+RANDOM%14000))
pids=()
cleanup() {
  for pid in "${pids[@]}"; do kill "$pid" 2>/dev/null || true; done
  rm -rf "$temp"
}
trap cleanup EXIT
for role in host observer guest; do
  XDG_DATA_HOME="$temp/$role" timeout 80 godot --headless --xr-mode off --path "$stage" --max-fps 60 --script "$testfile" -- "$role" "$temp" "$port" >"$temp/$role.log" 2>&1 &
  pids+=("$!")
done
result=0
for pid in "${pids[@]}"; do wait "$pid" || result=1; done
pids=()
for role in host observer guest; do
  cat "$temp/$role.log"
  grep -Eq "^RETURN101 $role checks=[1-9][0-9]* errors=0$" "$temp/$role.log" || result=1
  if grep -Eq 'ERROR:|^FAIL ' "$temp/$role.log"; then result=1; fi
done
exit "$result"
