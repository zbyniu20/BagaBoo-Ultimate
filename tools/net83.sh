#!/usr/bin/env bash
# Run concurrent games with actual WebRTC data channels & synthetic audio on Linux.
# Requires node peer@1.0.2 (peerjs), PulseAudio, Python 3 and the official RTC zip.
# BB83_PUBLIC=yes explicitly opts into PeerJS signalling; gameplay stays on loopback.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
: "${BBU_RTC_ZIP:?WebRTC archive}"
work=$(mktemp -d)
pa=""
sourcepid=""
trap 'if [[ -n "$sourcepid" ]];then kill "$sourcepid" 2>/dev/null||true;fi;if [[ -n "$pa" ]];then kill "$pa" 2>/dev/null||true;fi;rm -rf "$work"' EXIT
export XDG_DATA_HOME="$work/data"
mkdir -p "$XDG_DATA_HOME"
port=${BB83_PORT:-18982}
[[ "$port" =~ ^[0-9]+$ ]]
python3 tools/itch82.py "$work/game" --rtc-zip "$BBU_RTC_ZIP"
sed -i "s|wss://0.peerjs.com/peerjs|ws://127.0.0.1:$port/peerjs|;s/^const ICE=.*/const ICE=[{\"urls\":[\"stun:127.0.0.1:$port\"]}]/" "$work/game/itch/signal82.gd"
godot --headless --path "$work/game" --xr-mode off --import >"$work/import" 2>&1 || { tail "$work/import";exit 1; }
if grep -Eq '^ERROR:|^SCRIPT ERROR' "$work/import";then tail -30 "$work/import";exit 1;fi
aport=$((port+1000))
export PULSE_SERVER=tcp:127.0.0.1:$aport BB83_PULSE=1 PULSE_SOURCE=mock83.monitor PULSE_SINK=voice83
cat > "$work/pa" <<EOF
load-module module-native-protocol-tcp listen=127.0.0.1 port=$aport auth-ip-acl=127.0.0.1
load-module module-null-sink sink_name=voice83 rate=48000 channels=2
load-module module-null-sink sink_name=mock83 rate=48000 channels=2
set-default-sink voice83
set-default-source mock83.monitor
EOF
pulseaudio --daemonize=no --use-pid-file=no --exit-idle-time=-1 -nF "$work/pa" >"$work/audio" 2>&1 &
pa=$!
sleep 1
kill -0 "$pa"
pactl list sources short | grep -q 'mock83.monitor'
mode=${3:-voice}
if [[ "$mode" == virtual || "$mode" == migration-mic ]]; then
    python3 -c 'import math,sys,struct
b=b"".join(struct.pack("<h",int(6200*math.sin(math.tau*j/96))) for j in range(4800))
try:
    while True:sys.stdout.buffer.write(b)
except BrokenPipeError: pass' | pacat -p --raw --rate=48000 --channels=1 --format=s16le --device=mock83 --latency-msec=40 &
    sourcepid=$!
fi
suite=web83
if [[ "$mode" == migration || "$mode" == migration-mic ]];then suite=web84;fi
bash "tests/$suite.sh" "$work/game" "${1:-3}" "${2:-20}" "$port" "$mode"
