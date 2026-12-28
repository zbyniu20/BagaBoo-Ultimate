#!/usr/bin/env bash
# Create a disposable signed copy and verify it. The owner's APK remains unsigned.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/build-tools/36.1.0:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
openssl rand -hex 18 > "$work/pass"
keytool -genkeypair -alias qa -keystore "$work/qa.p12" -storepass:file "$work/pass" -keyalg RSA -keysize 3072 -dname CN=DisposableQA -validity 2
out="$work/candidate.apk"
apksigner sign --ks "$work/qa.p12" --ks-key-alias qa --ks-pass "file:$work/pass" --v2-signing-enabled true --v3-signing-enabled true --v4-signing-enabled false --out "$out" "$1"
apksigner verify --verbose "$out"
apksigner verify --min-sdk-version 24 --verbose "$out" |tee "$work/check"
grep -q 'v2 scheme.*true' "$work/check"
grep -q 'v3 scheme.*true' "$work/check"
zipalign -c -P 16 4 "$out"
apkanalyzer manifest print "$out" >"$work/manifest.xml"
if [[ "${2:-}" == "--solo101" ]];then
    python3 tests/android_artifact.py "$out"
    python3 tests/release_privacy.py "$out" HEAD
    python3 tests/packed83.py "$out" --solo101
    echo 'Solo 101 temporary copy verified'
    exit 0
fi
python3 tests/android_artifact.py "$out" --itch83
python3 tests/packed83.py "$out"
mkdir "$work/java"
javac --release 11 -classpath "$ANDROID_HOME/platforms/android-36/android.jar" -d "$work/java" integrations/itch/android/SessionVault.java tests/SessionVaultTest.java
java -ea -cp "$work/java" game.bagaboo.itch.SessionVaultTest
echo 'APK83 temporary copy verified'
