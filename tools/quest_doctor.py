#!/usr/bin/env python3
"""Read-only local checks for the private voice profile. No passwords or IDs in output."""
import hashlib
import os
from pathlib import Path
import re
import struct
import shutil
import subprocess
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "integrations/quest"))
import prepare as p
import verify

def path(key, default="/nonexistent"):
    return Path(os.getenv(key) or default).expanduser()

def digest(file):
    with file.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()

def private_file(key):
    file = p.outside(path(key))
    return (file.is_file() and file.stat().st_nlink == 1 and
            file.stat().st_uid == os.getuid() and not file.stat().st_mode & 0o077 and
            file.stat().st_size > 0)

def same_cert():
    if not all(private_file(k) for k in ("QUEST_KEY", "QUEST_PASSWORD_FILE")):
        return False
    # Export public certificate only. Never pass a password on the command line.
    der = subprocess.run(["keytool", "-exportcert", "-keystore", path("QUEST_KEY"),
                          "-alias", os.environ["QUEST_ALIAS"], "-storepass:file",
                          path("QUEST_PASSWORD_FILE")], check=True, capture_output=True,
                          stdin=subprocess.DEVNULL, timeout=30).stdout
    return hashlib.sha256(der).hexdigest().encode() == verify.cert(path("QUEST_SOLO"))

def main():
    failures = []
    def test(name, fn, remedy):
        try:
            ok = fn()
        except (OSError, KeyError, ValueError, RuntimeError, subprocess.SubprocessError,
                zipfile.BadZipFile, EOFError, verify.ET.ParseError, struct.error, AttributeError, IndexError, TypeError):
            ok = False
        if not ok:
            failures.append(name)
        print("PASS " + name if ok else "BLOCKED " + name + " — " + remedy)

    folder = Path.home()/".config/bagaboo-quest"
    client = path("QUEST_CLIENT_FILE",folder/"quest114.client.json")
    review = path("QUEST_REVIEW_FILE",folder/f"quest{p.PROFILE['code']}.deployment.json")
    sdk = path("QUEST_PRIVATE_SDK",Path.home()/"quest-private-sdk")
    android = path("ANDROID_HOME")
    test("Python",lambda: sys.version_info >= (3,11),"Użyj Python 3.11 lub wyższego.")
    test("Godot",lambda: subprocess.check_output(["godot","--version"],stderr=subprocess.DEVNULL,timeout=10).startswith(b"4.8.stable"),"Wskaż godot 4.8 stable w PATH.")
    test("JDK",lambda: all(shutil.which(k) for k in ("java","javac","keytool")),"Wskaż dotychczasowy JDK 21 w PATH.")
    for name in ("platforms/android-36/android.jar", "cmdline-tools/latest/bin/apkanalyzer",
                 "build-tools/36.1.0/apksigner","build-tools/36.1.0/aapt2","build-tools/36.1.0/zipalign",
                 "cmake/3.22.1/bin/cmake","cmake/3.22.1/bin/ninja"):
        test(name,lambda: (android/name).is_file(),"Sprawdź ANDROID_HOME i ten składnik SDK.")
    test("NDK",lambda: (path("ANDROID_NDK_ROOT")/"build/cmake/android.toolchain.cmake").is_file(),
         "Ustaw ANDROID_NDK_ROOT na katalog NDK 29.0.14206865.")
    for name in ("OVR_Platform.h","eos_sdk.h","eos_connect.h","eos_lobby.h","eos_lobby_types.h",
                 "eos_p2p.h","eos_android.h","eos_rtc.h","eos_rtc_audio.h","eos_rtc_audio_types.h"):
        test(name,lambda: (p.outside(sdk)/"include"/name).is_file(),"Uzupełnij include z pełnego licencjonowanego SDK.")
    for lib in ("libEOSSDK.so","libovrplatformloader.so"):
        test(lib,lambda: p.arm64((p.outside(sdk)/"arm64-v8a"/lib).read_bytes()),
             "Sprawdź arm64-v8a, wymagane ELF ARM64 i wyrównanie 16 KiB.")
    test("EOS AAR",lambda: bool(p.java_class(p.outside(sdk)/"eos-sdk.aar")),
         "Użyj eos-sdk.aar z tej samej wersji co libEOSSDK.so.")
    def template():
        with zipfile.ZipFile(p.outside(sdk)/"godot-android-source.zip") as z:
            return {"build.gradle","AndroidManifest.xml","gradlew"} <= set(z.namelist())
    test("Android source",template,"Sprawdź godot-android-source.zip z szablonów 4.8.")
    test("SDK voice",lambda: p.sdk_check(sdk,True) is None,"Sprawdź ścieżki, ręczne dołączenie, rozdzielone strumienie RTC i limit miejsc.")
    def check_client():
        data=p.private(client)
        return set(data)==set(p.FIELDS) and data[p.SECRET]=="" and p.check_ids(data) is None
    test("5 ID",check_client,"Sprawdź QUEST_CLIENT_FILE, pusty sekret, chmod 600 i zgodność z panelem.")
    test("Review",lambda: p.validate(p.private(client),p.private(review),True,without_secret=True) is None,
         "Po sprawdzeniu obu paneli wykonaj review.py --voice z nowym plikiem poza Git.")
    pins=(ROOT/"tools/quest.py").read_text()
    for key,pattern in (("XR_AAR",r"XR_SHA = '([a-f0-9]{64})'"), ("GODOT_TEMPLATE",r"template.read_bytes\(\)\).hexdigest\(\) != '([a-f0-9]{64})'")):
        expected=re.search(pattern,pins)
        test(key,lambda: expected and digest(path(key))==expected[1],
             "Wskaż przypięte pliki OpenXR 1.1.65 oraz android_release.apk Godot 4.8.")
    test("QUEST_SOLO",lambda: bool(verify.inspect(p.outside(path("QUEST_SOLO")))),
         "Wskaż oryginalny podpisany APK 111 poza Git, sprawdź narzędzia SDK.")
    for key in ("QUEST_KEY","QUEST_PASSWORD_FILE"):
        test(key,lambda: private_file(key),"Wskaż istniejący prywatny plik poza Git, uprawnienia 600.")
    test("QUEST_ALIAS",lambda: bool(os.getenv("QUEST_ALIAS")),"Wskaż dotychczasowy alias.")
    test("Certyfikat",same_cert,"Sprawdź klucz, alias, plik hasła i zgodność podpisu z APK 111.")
    print("Portal i urządzenie wymagają niezależnej próby. Blokady lokalne =",len(failures))
    return 2 if failures else 0

if __name__=="__main__":
    sys.exit(main())
