#!/usr/bin/env bash
# Run locally. Passwords are read by apksigner from the terminal.
set -euo pipefail
umask 077
export PATH="${ANDROID_HOME:-$HOME/Android/Sdk}/build-tools/36.1.0:$PATH"
apk=${1:?unsigned APK}
key=${2:?original keystore}
alias=${3:?alias}
out="${apk%-unsigned.apk}-signed.apk"
[[ -s $apk && -s $key && ! -e $out ]] || exit 1
zipalign -c -P 16 4 "$apk"
apksigner sign --ks "$key" --ks-key-alias "$alias" --v2-signing-enabled true --v3-signing-enabled true --v4-signing-enabled false --out "$out" "$apk"
apksigner verify --verbose --print-certs "$out"
zipalign -c -P 16 4 "$out"
sha256sum "$out"
