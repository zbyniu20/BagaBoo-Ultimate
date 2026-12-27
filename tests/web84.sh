#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=$(realpath "$1")
n=${2:-30}
seconds=${3:-180}
[[ "$n" =~ ^[0-9]+$ && "$seconds" =~ ^[0-9]+$ ]] && (( n>=4 && n<=30 && seconds>=60 )) || exit 2
export BB84_TEST_RUN=local
port=${4:-18982}
dir=$(mktemp -d)
echo "RTC84 test directory $dir"
peerjs --host 127.0.0.1 --port "$port" --path / >"$dir/signal" 2>&1 &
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
    XDG_DATA_HOME="$dir/data$i" timeout "$((seconds+90))" godot --display-driver headless --audio-driver "$driver" --path "$project" --max-fps 25 --xr-mode off --script "$PWD/tests/web84.gd" -- "$i" "$n" "$seconds" "$dir/room" ${5:-} >"$dir/$i.log" 2>&1 &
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
wait "${pids[0]}" || [[ $? == 137 ]] || bad=1
for pid in "${pids[@]:1}";do wait "$pid" || bad=1;done
for log in "$dir"/*.log;do
    grep -E "joined ms|window |recovered |STATS84 |RESULT84 |CRASH84|failure" "$log" || tail -15 "$log"
    if grep -E '^ERROR:|^SCRIPT ERROR|leaked at exit' "$log" | grep -vE '^ERROR: rtc::impl::IceTransport::LogCallback@[0-9]+: juice: (getifaddrs failed, errno=1|Failed to gather local host candidates)$'; then bad=1;fi
    if [[ "$log" == "$dir/0.log" ]]; then grep -q '^CRASH84' "$log" || bad=1
    else grep -q '^RESULT84 true' "$log" || bad=1;fi
done
exit "$bad"
