#!/usr/bin/env bash
# Run only with licensed local dependencies and an approved private configuration.
# No uploads, APK installation, server startup or portal actions.
set -euo pipefail
umask 077
unset EOS_CLIENT_SECRET META_APP_SECRET
ulimit -c 0
mode=${1:-}
args=()
verify=()
case "$mode" in
  diagnostic) name="Quest ID"; args+=(--diagnostic) ;;
  online|voice) name="Quest Online" ;;
  *) echo "Use diagnostic, online or voice" >&2; exit 2 ;;
esac
: "${QUEST_PRIVATE_SDK:?external vendor directory}"
args+=(--sdk "$QUEST_PRIVATE_SDK")
if [[ -n ${QUEST_CLIENT_FILE:-} ]]; then args+=(--client "$QUEST_CLIENT_FILE"); fi
if [[ $mode != diagnostic && -n ${QUEST_REVIEW_FILE:-} ]]; then args+=(--review "$QUEST_REVIEW_FILE"); fi
if [[ $mode != diagnostic && -n ${QUEST_CLOUD_FILE:-} ]]; then
    args+=(--cloud-file "$QUEST_CLOUD_FILE")
    verify+=(--cloud-file "$QUEST_CLOUD_FILE")
fi
if [[ $mode = voice ]]; then args+=(--voice); verify+=(--voice); fi
if [[ $mode == diagnostic ]]; then
    python3 integrations/quest/prepare.py "${args[@]}"
else
    python3 integrations/quest/prepare.py "${args[@]}" --preflight
    args+=(--prompt-secret)
fi
python3 tools/quest_doctor.py --profile "$mode"
: "${ANDROID_HOME:?SDK}" "${QUEST_OUT:?new external directory}" "${QUEST_SOLO:?signed 111}" "${GODOT_TEMPLATE:?Godot 4.8 release template}" "${XR_AAR:?OpenXR 1.1.65}"
: "${QUEST_KEY:?existing keystore}" "${QUEST_ALIAS:?alias}" "${QUEST_PASSWORD_FILE:?private password file}"
# Only a verified APK survives an ordinary exit. Intermediates include credentials.
python3 - "$QUEST_OUT" <<'PYOUT'
import sys
sys.path.insert(0,"integrations/quest")
from prepare import outside, Blocked
try:
    outside(sys.argv[1]).mkdir(mode=0o700)
except (Blocked,OSError):
    sys.exit("BLOCKED: new external output directory required")
PYOUT
result="$QUEST_OUT/Quest-$mode.apk"
work=$(mktemp -d "$QUEST_OUT/.build.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
QUEST_OUT="$work/stage"
export GRADLE_USER_HOME="$work/gradle"
# Disposable settings only. Avoid competing Gradle, Kotlin and Ninja jobs.
mkdir -m 700 "$GRADLE_USER_HOME"
export CMAKE_BUILD_PARALLEL_LEVEL=1
cat > "$GRADLE_USER_HOME/gradle.properties" <<'PROPERTIES'
org.gradle.daemon=false
org.gradle.parallel=false
org.gradle.workers.max=1
org.gradle.jvmargs=-Xmx896m -XX:MaxMetaspaceSize=384m -XX:ActiveProcessorCount=1 -Dfile.encoding=UTF-8
kotlin.compiler.execution.strategy=in-process
org.gradle.caching=false
PROPERTIES
python3 integrations/quest/prepare.py "${args[@]}" --out "$QUEST_OUT"
export PATH="$ANDROID_HOME/build-tools/36.1.0:$PATH"
out="$QUEST_OUT/Quest-$mode.apk"
if [[ $mode = diagnostic ]]; then verify+=(--diagnostic "$out" --meta "$QUEST_CLIENT_FILE"); else verify+=(--online "$out" --review "$QUEST_REVIEW_FILE"); fi
python3 tools/xr66.py "$QUEST_OUT/game"
godot --headless --path "$QUEST_OUT/game" --xr-mode off --import
godot --headless --path "$QUEST_OUT/game" --xr-mode off --script "$PWD/tools/mix.gd"
godot --headless --path "$QUEST_OUT/game" --xr-mode off --import
godot --headless --path "$QUEST_OUT/game" --xr-mode off --export-release "$name" "$QUEST_OUT/base.apk"
python3 tools/quest.py "$QUEST_OUT/base.apk" "$XR_AAR" "$GODOT_TEMPLATE" "$QUEST_OUT/xr.apk"
zipalign -P 16 4 "$QUEST_OUT/xr.apk" "$QUEST_OUT/aligned.apk"
apksigner sign --ks "$QUEST_KEY" --ks-key-alias "$QUEST_ALIAS" --ks-pass "file:$QUEST_PASSWORD_FILE" \
  --v2-signing-enabled true --v3-signing-enabled true --v4-signing-enabled false --out "$out" "$QUEST_OUT/aligned.apk"
python3 integrations/quest/verify.py "$QUEST_SOLO" "${verify[@]}"
mv -- "$out" "$result"
(cd "$(dirname "$result")" && sha256sum "$(basename "$result")" >SHA256SUMS && sha256sum -c SHA256SUMS && cat SHA256SUMS)
