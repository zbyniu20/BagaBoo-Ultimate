#!/usr/bin/env bash
# Linux / Chromebook. No automatic SDK installation, upload or device reset.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
unset EOS_CLIENT_SECRET META_APP_SECRET
mode=${2:-voice}
case "$mode" in diagnostic|voice|online) ;; *) echo "Use diagnostic, online or voice"; exit 2;; esac
bb="$HOME/.config/bagaboo-quest"
code=$(python3 - "$mode" <<'PY'
import json,sys
from pathlib import Path
base=Path("integrations/quest")
print(json.loads((base/("diagnostic" if sys.argv[1]=="diagnostic" else "")/"profile.json").read_text())["code"])
PY
)
export QUEST_PRIVATE_SDK="${QUEST_PRIVATE_SDK:-$HOME/quest-private-sdk}"
if [[ $mode == diagnostic ]]; then
    export QUEST_CLIENT_FILE="${QUEST_META_FILE:-$bb/probe$code.meta.json}"
else
    export QUEST_CLIENT_FILE="${QUEST_CLIENT_FILE:-$bb/quest114.client.json}"
fi
export QUEST_REVIEW_FILE="${QUEST_REVIEW_FILE:-$bb/quest$code.deployment.json}"
export ANDROID_HOME="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
export ANDROID_NDK_ROOT="${ANDROID_NDK_ROOT:-$ANDROID_HOME/ndk/29.0.14206865}"
export GODOT_TEMPLATE="${GODOT_TEMPLATE:-$HOME/.local/share/godot/export_templates/4.8.stable/android_release.apk}"
export QUEST_OUT="${QUEST_OUT:-$bb/build$code-$mode}"
case "${1:-check}" in
  check) exec python3 tools/quest_doctor.py --profile "$mode" ;;
  ids) exec python3 integrations/quest/prepare.py --check-ids --client "$QUEST_CLIENT_FILE" ;;
  review)
    mkdir -p "$bb"
    if [[ $mode == diagnostic ]]; then
        exec python3 tools/quest_meta_review.py --out "$QUEST_CLIENT_FILE"
    fi
    args=()
    if [[ $mode == voice ]]; then args+=(--voice); fi
    if [[ -n ${QUEST_CLOUD_FILE:-} ]]; then args+=(--cloud-file "$QUEST_CLOUD_FILE"); fi
    exec python3 integrations/quest/review.py --client "$QUEST_CLIENT_FILE" --review "$QUEST_REVIEW_FILE" "${args[@]}" ;;
  build)
    mkdir -p "$bb"
    if [[ -e "$QUEST_OUT" ]]; then echo "BLOCKED • choose a fresh QUEST_OUT path, existing output kept"; exit 2; fi
    exec bash tools/quest_private.sh "$mode" ;;
  verify)
    apk="$QUEST_OUT/Quest-$mode.apk"
    args=()
    if [[ $mode == diagnostic ]]; then
        args+=(--diagnostic "$apk" --meta "$QUEST_CLIENT_FILE")
    else
        args+=(--online "$apk" --review "$QUEST_REVIEW_FILE")
        if [[ -n ${QUEST_CLOUD_FILE:-} ]]; then args+=(--cloud-file "$QUEST_CLOUD_FILE"); fi
        if [[ $mode == voice ]]; then args+=(--voice); fi
    fi
    python3 integrations/quest/verify.py "$QUEST_SOLO" "${args[@]}"
    (cd "$QUEST_OUT" && grep -Ex "[0-9a-f]{64}  Quest-$mode[.]apk" SHA256SUMS | sha256sum --strict -c -) ;;
  *) echo "Use check, ids, review, build or verify"; exit 2 ;;
esac
