#!/usr/bin/env bash
# Run from repository root with Godot 4.8 and Python 3.11+.
set -euo pipefail
umask 077
python3 tests/quest/preflight24.py
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -a game "$work/game"
export XDG_DATA_HOME="$work/data"
PYTHONPATH=integrations/quest python3 -c 'from prepare import wire, Path, sys; wire(Path(sys.argv[1]))' "$work/game"
run_test() {
    timeout 160 godot --headless --path "$work/game" --xr-mode off "$@" > "$work/log" 2>&1 || { tail -40 "$work/log"; exit 1; }
    if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL ' "$work/log"; then tail -40 "$work/log"; exit 1; fi
    tail -10 "$work/log"
}
if [ ! -e "$work/game/assets/station_bank.res" ]; then run_test --script "$PWD/tools/mix.gd"; fi
if [ ! -d "$work/game/.godot/imported" ]; then run_test --import; fi
check_game_language() {
    for locale in pl de; do
        run_test --language "$locale" --script "$PWD/tests/quest/default_language.gd"
        grep -q '^PASS English ' "$work/log"
    done
}
check_game_language
run_test --script "$PWD/tests/quest/relay22.gd"
run_test --script "$PWD/tests/quest/ab.gd"
grep -q '^PASS A/B' "$work/log"
python3 tests/quest/duo22.py "$work/game"
run_test --script "$PWD/tests/quest/party_policy.gd"
run_test --script "$PWD/tests/quest/shift24.gd"
run_test --script "$PWD/tests/quest/recovery24.gd"
run_test --script "$PWD/tests/quest/meta_id.gd"
run_test --script "$PWD/tests/quest/field26.gd"
QUEST_FIELD26=1 python3 tests/quest/party23.py "$work/game" 2 3 4 5 6
run_test --script "$PWD/tests/quest/party23.gd" -- cycles
python3 tests/quest/party23.py "$work/game"
QUEST_SHIFT24=1 python3 tests/quest/party23.py "$work/game" 3 6
g++ -std=c++17 -Wall -Wextra -Werror tests/quest/seats.cpp -o "$work/seats"
"$work/seats"
g++ -std=c++17 -Wall -Wextra -Werror tests/quest/roster.cpp -o "$work/roster"
"$work/roster"
run_test --script "$PWD/tests/audit23.gd"
if [[ ${QUEST_SOAK:-0} == 1 ]]; then
    timeout 1900 godot --headless --path "$work/game" --xr-mode off --script "$PWD/tests/quest/soak23.gd" -- 1800 >"$work/soak.log" 2>&1 || { tail "$work/soak.log"; exit 1; }
    if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL ' "$work/soak.log"; then exit 1; fi
    tail -1 "$work/soak.log"
fi
for suite in "$@"; do run_test --script "$PWD/tests/$suite.gd"; done
g++ -std=c++17 -Wall -Wextra -Werror tests/quest/probe.cpp -o "$work/probe"
"$work/probe"
g++ -std=c++17 -Wall -Wextra -Werror tests/quest/voice.cpp -o "$work/voice"
"$work/voice"
rm -rf "$work/game/quest"
cp game/scenes/station.tscn "$work/game/scenes/"
cp game/scripts/director.gd "$work/game/scripts/"
check_game_language
PYTHONPATH=integrations/quest python3 -c 'from prepare import wire, Path, sys; wire(Path(sys.argv[1]),True)' "$work/game"
run_test --script "$PWD/tests/quest/diagnostic.gd"
grep -q '^PASS probe ' "$work/log"
check_game_language
