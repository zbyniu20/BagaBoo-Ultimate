#!/usr/bin/env bash
# Run a full-scene test with a private clocked audio output.
# No system sound devices or microphone sources are loaded.
set -euo pipefail
umask 077
export STATION_QA_ASSETS=${1:?directory containing assets extracted from the signed APK}
test -s "$STATION_QA_ASSETS/project.binary"
scenario=${2:-traffic.gd}
case "$scenario" in
    traffic.gd|full_peer.gd) count=30 ;;
    blackout_peer.gd|social_peer.gd) count=${3:-2} ;;
    invite_peer.gd|city_peer.gd|cup_peer.gd|vault_peer.gd) count=2 ;;
    *) exit 2 ;;
esac
scratch=$(mktemp -d)
export PULSE_RUNTIME_PATH="$scratch" PULSE_STATE_PATH="$scratch"
port=$(python3 -c 'import socket
with socket.socket() as s:
    s.bind(("127.0.0.1",0))
    print(s.getsockname()[1])')
export PULSE_SERVER="tcp:127.0.0.1:$port" PULSE_COOKIE="$scratch/cookie"
export STATION_QA_AUDIO=PulseAudio
pulseaudio -n --daemonize=no --use-pid-file=no --exit-idle-time=-1 \
    -L "module-native-protocol-tcp listen=127.0.0.1 port=$port auth-cookie=$scratch/cookie" \
    -L "module-null-sink sink_name=station rate=48000 channels=2" >"$scratch/audio.log" 2>&1 &
audio=$!
cleanup() {
    kill "$audio" 2>/dev/null || true
    wait "$audio" || true
    rm -rf -- "$scratch"
}
trap cleanup EXIT
for i in {1..50}; do
    if pactl info >/dev/null 2>&1; then break; fi
    sleep .1
done
pactl list short sinks | grep -w station || { cat "$scratch/audio.log"; exit 1; }
python3 tests/full_session.py "$count" "$scenario"
