#!/usr/bin/env bash
# Run from repository root with Godot 4.8 and Python 3.11+.
set -euo pipefail
umask 077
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
