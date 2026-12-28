#!/usr/bin/env bash
# bash tools/verify165.sh /solo165/game /itch165/game [/solo140/game /itch140/game]
# Existing imported disposable projects only. No build, download or deployment.
set -eu
test "$#" -eq 2 || test "$#" -eq 4
cd "$(dirname "$0")/.."
export BBU_500=1
for profile in "$1" "$2"; do
  for source in game/scripts/*.gd game/scripts/*.gdshader; do
    cmp "$source" "$profile/scripts/${source##*/}"
  done
  python3 tools/suites101.py "$profile"
  python3 tools/suites101.py "$profile" intro115 train106 handoff115 replay115 \
    crossroads111 islands110 offline114 first_port114 getaway101 starts119 \
    signal120 campaign125 routes125 hunters130 harbor135 accept140 controls140 layout140 \
    visitor155 spur150 port160 locale165 palms165 diversity165
  python3 tests/persistence101.py "$profile"
done
# Both simulations use the same local game port. Keep them sequential.
python3 tools/suites101.py "$2" pair160
python3 tools/suites101.py "$2" loop130
python3 tools/suites101.py "$2" raid165
for suite in languages style28 isolation privacy safety raid vault_recovery coast night blackout cup; do
  python3 "tests/$suite.py"
done
if [ "$#" -eq 4 ]; then
  bash tools/upgrade115.sh "$3" "$1" 101.0.0-alpha.1
  bash tools/upgrade115.sh "$4" "$2" 101.0.0-test.1
fi
