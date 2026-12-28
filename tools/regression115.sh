#!/usr/bin/env bash
# Local source-only checks. Run with bash from a clean checkout on Linux.
set -euo pipefail
cd "$(dirname "$0")/.."
stage="$(mktemp -d)"
trap 'rm -rf -- "$stage"' EXIT
mkdir "$stage/solo"
cp -R game "$stage/solo/game"
python3 tools/itch82.py "$stage/itch/game"
for variant in solo itch; do
    echo "Testing $variant"
    project="$stage/$variant/game"
    export XDG_DATA_HOME="$stage/$variant/data"
    mkdir -p "$XDG_DATA_HOME"
    godot --headless --path "$project" --xr-mode off --import
    godot --headless --path "$project" --xr-mode off --script "$PWD/tools/mix.gd"
    godot --headless --path "$project" --xr-mode off --import
    python3 tools/suites101.py "$project"
    python3 tools/suites101.py "$project" intro115 train106 handoff115 replay115 crossroads111 islands110 offline114 first_port114 getaway101
done
python3 tests/persistence101.py "$stage/solo/game"
python3 tests/cloud83.py
