#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=$(realpath "$1")
n=${2:-3}
seconds=${3:-12}
port=${4:-18982}
dir=$(mktemp -d)
if [[ "${BB83_PUBLIC:-}" == yes ]];then
    python3 tests/peer83.py "$port" >"$dir/signal" 2>&1 &
else
    peerjs --host 127.0.0.1 --port "$port" --path / >"$dir/signal" 2>&1 &
fi
server=$!
python3 tests/stun83.py "$port" >"$dir/stun" 2>&1 &
stun=$!
trap 'kill "$server" "$stun" 2>/dev/null || true;rm -rf "$dir"' EXIT
sleep 1
kill -0 "$server"
grep -q "ws://127.0.0.1:$port/peerjs" "$project/itch/signal82.gd"
pids=()
driver=Dummy
if [[ -n "${BB83_PULSE:-}" ]];then driver=PulseAudio;fi
for ((i=0;i<n;i++)); do
    mkdir "$dir/data$i"
    XDG_DATA_HOME="$dir/data$i" timeout "$((seconds+55))" godot --display-driver headless --audio-driver "$driver" --path "$project" --max-fps 90 --xr-mode off --script "$PWD/tests/web83.gd" -- "$i" "$n" "$seconds" "$dir/room" ${5:-} >"$dir/$i.log" 2>&1 &
    pids+=("$!")
    if (( i == 0 ));then
        for j in {1..160};do
            if [[ -s "$dir/room" ]] || ! kill -0 "${pids[0]}" 2>/dev/null;then break;fi
            sleep .1
        done
        if [[ ! -s "$dir/room" ]]; then tail -30 "$dir/0.log"; tail "$dir/signal"; exit 1;fi
    fi
done
bad=0
for pid in "${pids[@]}";do wait "$pid" || bad=1;done
for log in "$dir"/*.log;do
    tail -20 "$log"
    if grep -E '^ERROR:|^SCRIPT ERROR|leaked at exit' "$log" | grep -vE '^ERROR: rtc::impl::IceTransport::LogCallback@[0-9]+: juice: (getifaddrs failed, errno=1|Failed to gather local host candidates)$'; then bad=1;fi
    grep -q '^RTC83 ' "$log" || bad=1
done
if [[ "${BB83_PUBLIC:-}" == yes ]];then sort "$dir/signal"|uniq -c;fi
exit "$bad"
