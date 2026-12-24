#!/usr/bin/env python3
"""Read-only local checks for the private voice profile. No passwords or IDs in output."""
import argparse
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

def check_native(sdk, mode):
    # Syntax-check the exact translation unit with the owner's Android sysroot.
    # No temporary client credentials, link step, or platform login.
    clang = path("ANDROID_NDK_ROOT")/"toolchains/llvm/prebuilt/linux-x86_64/bin/clang++"
    if not clang.is_file() or not (p.outside(sdk)/"include/OVR_Platform.h").is_file(): return False
    source = "diagnostic/probe.cpp" if mode=="diagnostic" else "native/bridge.cpp"
    args = [clang, "--target=aarch64-linux-android29", "-std=c++17", "-fsyntax-only",
            "-I", sdk/"include", ROOT/"integrations/quest"/source]
    if mode=="voice": args.append("-DBAGA_RTC=1")
    if mode!="diagnostic" and os.environ.get("QUEST_CLOUD_FILE"): args.append("-DBAGA_PDS=1")
    result = subprocess.run(args,capture_output=True,timeout=90,stdin=subprocess.DEVNULL)
    if result.returncode:
        # Keep paths, source lines and account values out of the checklist.
        for line in result.stderr.decode(errors="replace").splitlines():
            match=re.search(r"(bridge.cpp|probe.cpp|pair.inc|storage.inc|voice.inc|guest_list.hpp):(\d+):\d+: .*error:",line)
            if match:
                print("C++",match[1],match[2])
                break
    return result.returncode==0

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--profile",choices=["diagnostic","online","voice"],default="voice")
    mode=parser.parse_args().profile
    diag=mode=="diagnostic"
    voice=mode=="voice"
    print("Quest",mode,"versionCode",(p.DIAG if diag else p.PROFILE)["code"])
    print("Home • wolne MiB",shutil.disk_usage(Path.home()).free//1048576)
    if Path("/proc/meminfo").is_file():
        for stat in Path("/proc/meminfo").read_text().splitlines():
            if stat.startswith(("MemAvailable:", "SwapFree:")): print(stat.split(":")[0],"MiB",int(stat.split()[1])//1024)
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
    client = path("QUEST_CLIENT_FILE",folder/(f"probe{p.DIAG['code']}.meta.json" if diag else "quest114.client.json"))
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
        if diag and name.startswith("eos"): continue
        if not voice and name.startswith("eos_rtc"): continue
        test(name,lambda: (p.outside(sdk)/"include"/name).is_file(),"Uzupełnij include z pełnego licencjonowanego SDK.")
    for lib in ("libEOSSDK.so","libovrplatformloader.so"):
        if diag and lib=="libEOSSDK.so": continue
        test(lib,lambda: p.arm64((p.outside(sdk)/"arm64-v8a"/lib).read_bytes()),
             "Sprawdź arm64-v8a, wymagane ELF ARM64 i wyrównanie 16 KiB.")
    if not diag: test("EOS AAR",lambda: bool(p.java_class(p.outside(sdk)/"eos-sdk.aar")),
         "Użyj eos-sdk.aar z tej samej wersji co libEOSSDK.so.")
    def template():
        with zipfile.ZipFile(p.outside(sdk)/"godot-android-source.zip") as z:
            return {"build.gradle","AndroidManifest.xml","gradlew"} <= set(z.namelist())
    test("Android source",template,"Sprawdź godot-android-source.zip z szablonów 4.8.")
    test("SDK "+mode,lambda: p.sdk_check(sdk,voice,diag) is None,"Sprawdź dystrybucję SDK dla wybranego profilu.")
    test("C++ ARM64",lambda: check_native(sdk,mode),"Sprawdź NDK i zgodność nagłówków z mostem C++.")
    def check_client():
        data=p.private(client)
        return set(data)==set(p.FIELDS) and data[p.SECRET]=="" and p.check_ids(data) is None
    if diag:
        test("Meta review",lambda: p.validate_meta(p.private(client)) is None,"Potwierdź wariant Meta ID w prywatnym pliku przeglądu.")
    else:
        test("5 ID",check_client,"Sprawdź QUEST_CLIENT_FILE, pusty sekret, chmod 600 i zgodność z panelem.")
        test("Review",lambda: p.validate(p.private(client),p.private(review),voice,without_secret=True,cloud=os.environ.get("QUEST_CLOUD_FILE")) is None,
             "Po sprawdzeniu obu paneli wykonaj review.py dla tego profilu z nowym plikiem poza Git.")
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
