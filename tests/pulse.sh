set -eu
export STATION_QA_AUDIO=PulseAudio
export XDG_RUNTIME_DIR=$(mktemp -d)
export PULSE_SERVER=tcp:127.0.0.1:24713
pulseaudio --daemonize=no --use-pid-file=no --exit-idle-time=-1 -n --load="module-null-sink sink_name=StationQA" --load="module-native-protocol-tcp listen=127.0.0.1 port=24713 auth-ip-acl=127.0.0.1" > "$XDG_RUNTIME_DIR/server.log" 2>&1 &
pid=$!
trap 'kill "$pid"' EXIT
sleep 1
pactl info > "$XDG_RUNTIME_DIR/info"
"$@"
