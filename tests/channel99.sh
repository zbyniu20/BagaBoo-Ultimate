#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export XDG_DATA_HOME="$work/data"
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$work/key" 2>/dev/null
openssl pkey -in "$work/key" -pubout -out "$work/pub"
python3 tools/feed99.py https://example.itch.io/demo 201 "$work/key" "$work/update"
mkdir "$work/staged"
cp game/scripts/release99.gd "$work/staged/"
printf '[application]\nconfig/name="Feed QA"\n' >"$work/staged/project.godot"
cat > "$work/staged/check.gd" <<'GODOT'
extends SceneTree
func _initialize():
	var f=preload("res://release99.gd").new()
	var p=OS.get_cmdline_user_args()[0]
	f.key=FileAccess.get_file_as_string(p+"/pub")
	var msg=FileAccess.get_file_as_string(p+"/update")
	var ok=f.accept(msg) and f.link=="https://example.itch.io/demo" and not f.accept(msg.replace("201","202")) and not f.accept("{}")
	print("channel99 ",ok)
	f.free()
	quit(int(not ok))
GODOT
timeout 15 godot --headless --path "$work/staged" --script res://check.gd -- "$work"
