#!/usr/bin/env bash
# Run only against separately imported, disposable local Solo and itch copies.
# Usage: bash tools/verify140.sh /.../solo/game /.../itch/game
set -eu
test "$#" -eq 2
cd "$(dirname "$0")/.."
export BBU_500=1
for profile in "$1" "$2"; do
  for source in game/scripts/*.gd; do
    cmp "$source" "$profile/scripts/${source##*/}"
  done
  python3 tools/suites101.py "$profile"
  python3 tools/suites101.py "$profile" intro115 train106 handoff115 replay115 \
    crossroads111 islands110 offline114 first_port114 getaway101 starts119 \
    signal120 campaign125 routes125 hunters130 harbor135 accept140 controls140 layout140
  python3 tests/persistence101.py "$profile"
done
# Separate, local-only itch loopback. Never included in the Solo pass.
python3 tools/suites101.py "$2" loop130
