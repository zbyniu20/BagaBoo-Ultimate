"""Install the private Alpha 7.1 or bridge its room. No admin PIN or microphone grant."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
from contextlib import contextmanager

APP = "com.zbyniu20.bagabooultimate"
COMPONENT = APP + "/com.godot.game.GodotApp"
EXPECTED = "1238d075dd129c9cb62c7866491226960b7f1c0d02129dfe8220ee0ff5711edb"
PORT = "tcp:18559"


def verify(path):
    if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest()!=EXPECTED:
        raise ValueError("File differs from the signed BagaBoo Ultimate 7.1.0-alpha.1 APK.")


def find_adb():
    binary = "adb.exe" if os.name=="nt" else "adb"
    for key in ("ANDROID_HOME","ANDROID_SDK_ROOT"):
        if os.getenv(key):
            exe = Path(os.environ[key])/"platform-tools"/binary
            if exe.is_file(): return str(exe)
    result = shutil.which(binary)
    if not result: raise RuntimeError("ADB missing. Put Android Platform Tools on PATH.")
    return result


def adb(*args):
    p = subprocess.run([find_adb(),*args],capture_output=True,text=True,timeout=140)
    if p.returncode: raise RuntimeError(p.stderr.strip() or p.stdout.strip() or "ADB failed")
    return p.stdout.strip()


def devices(wanted):
    rows=[row.split() for row in adb("devices").splitlines() if row.strip()]
    allowed=[r[0] for r in rows if len(r)>1 and r[1]=="device"]
    if not wanted and len(allowed)!=1:
        raise ValueError("Connect one authorized headset or pass --serial for each headset.")
    selected=list(dict.fromkeys(wanted or allowed))
    for serial in selected:
        if serial not in allowed: raise ValueError("Headset not authorized or disconnected.")
        model=adb("-s",serial,"shell","getprop","ro.product.model")
        if not re.search(r"\bquest\s*3s?\b",model,re.I):
            raise ValueError("Expected a Quest 3 or Quest 3S. No install performed.")
    return selected


def installed(serial):
    info=adb("-s",serial,"shell","dumpsys","package",APP)
    return bool(re.search(r"\bversionCode=109\b",info) and "versionName=7.1.0-alpha.1" in info)


def preflight(serial,apk):
    verify(apk)
    api=adb("-s",serial,"shell","getprop","ro.build.version.sdk")
    abis=adb("-s",serial,"shell","getprop","ro.product.cpu.abilist")
    if not api.isdigit() or int(api)<29 or "arm64-v8a" not in abis.split(","):
        raise ValueError("This APK needs Android API 29+ and arm64-v8a.")
    info=adb("-s",serial,"shell","dumpsys","package",APP)
    match=re.search(r"\bversionCode=(\d+)",info)
    if match and int(match.group(1))>109:
        raise ValueError("Newer version already installed. No downgrade or uninstall.")
    mode="update" if match else "first installation"
    storage=adb("-s",serial,"shell","df","-k","/data").splitlines()
    if storage and len(storage[-1].split())>=4 and storage[-1].split()[3].isdigit():
        free=int(storage[-1].split()[3])*1024
        if free<apk.stat().st_size: raise ValueError("Not enough space for the APK on /data.")
        print("Free space on /data:",free//1048576,"MiB")
    else:
        print("Free space unknown. Android will check during installation.")
    print("Preflight:",mode,"API",api,"ARM64. Installation keeps existing data.")


def startup(serial):
    if not installed(serial): raise RuntimeError("Alpha 7.1 is missing.")
    pid=adb("-s",serial,"shell","pidof",APP)
    if not pid.isdigit(): raise RuntimeError("Open the game first.")
    log=adb("-s",serial,"logcat","-d","--pid="+pid,"-v","raw","-e","BBU109_(XR|READY)")
    if pid!=adb("-s",serial,"shell","pidof",APP):
        raise RuntimeError("Session changed. Run the check again.")
    # Report only two fixed markers. Never write raw logcat, identities or mic data.
    events={line.strip() for line in log.splitlines()}
    xr="BBU109_XR" in events
    ready="BBU109_READY" in events
    print("OpenXR init marker:",xr,"Controller confirmation marker:",ready)
    if not xr or not ready:
        raise RuntimeError("Startup not confirmed in current log. Put on the headset, release controls and press A when prompted. Check again.")
    print("Startup signals found. Verify both eyes, sound and motion in the headset.")


def install(serial, apk):
    preflight(serial,apk)
    out=adb("-s",serial,"install","-r",str(apk.resolve()))
    if "Success" not in out or not installed(serial):
        raise RuntimeError("Could not verify the installed Alpha 7.1. Keep existing application data.")
    print("BagaBoo Ultimate Alpha 7.1 installed and version verified.")


def launch(serial):
    if not installed(serial): raise RuntimeError("Alpha 7.1 is missing.")
    out=adb("-s",serial,"shell","am","start","-W","-n",COMPONENT)
    if "Status: ok" not in out or "Error" in out: raise RuntimeError("Android did not start GodotApp.")
    time.sleep(6)
    if not adb("-s",serial,"shell","pidof",APP):
        raise RuntimeError("Game process unavailable after launch.")
    print("Process present after six seconds. Confirm the image in both eyes on the headset.")


@contextmanager
def bridge(serials):
    created=[]
    try:
        for serial in serials:
            adb("-s",serial,"reverse","--no-rebind",PORT,PORT)
            created.append(serial)
        yield
    finally:
        for serial in created:
            try: adb("-s",serial,"reverse","--remove",PORT)
            except (RuntimeError,subprocess.SubprocessError,OSError):
                print("USB mapping unavailable during cleanup.",file=sys.stderr)


def read_counters(log):
    fields={"frames","seconds","p95_ms","p99_ms","peak_ms","over_72_hz","over_90_hz","interruptions"}
    for line in reversed(log.splitlines()):
        if "BBU109_FRAMES " not in line: continue
        try:
            row=json.loads(line.partition("BBU109_FRAMES ")[2])
        except ValueError:
            continue
        if not isinstance(row,dict) or set(row)!=fields: continue
        if any(type(n) not in (int,float) or not 0<=n<=1e12 for n in row.values()): continue
        if any(row[k]!=int(row[k]) for k in fields-{"seconds","peak_ms"}): continue
        if not 0<=row["over_72_hz"]<=row["over_90_hz"]<=row["frames"]: continue
        if not 0<=row["p95_ms"]<=row["p99_ms"]<=250: continue
        if not row["frames"] or not row["seconds"]: break
        return row
    raise ValueError("No valid sample. Play, export under Game status, keep the game open and retry.")


def interpret(sample):
    """Only numeric counters already approved by read_counters. No raw device log."""
    frames=sample["frames"]
    seconds=sample["seconds"]
    lines=["# BagaBoo Ultimate 109 · pomiar sesji", "",
           f'Próbka obejmuje {frames} klatek w ciągu {seconds:.1f} s. Średnio {frames/seconds:.1f} kl./s.',
           "", "| Budżet | Klatki ponad budżetem | Udział |", "| --- | ---: | ---: |"]
    for hz in [72,90]:
        late=sample[f"over_{hz}_hz"]
        lines.append(f"| {hz} Hz ({1000/hz:.2f} ms) | {late} | {100*late/frames:.2f}% |")
    lines.extend(["", f'P95 wynosi {sample["p95_ms"]} ms, P99 wynosi {sample["p99_ms"]} ms. Najdłuższy odstęp to {sample["peak_ms"]:.2f} ms.',
                  "", "Czasy dotyczą klatek aplikacji. Progi 72 i 90 Hz są punktami odniesienia. Aktywna częstotliwość gogli nie jest odczytywana."])
    if seconds<60: lines.extend(["", "Krótka próbka. Powtórz pomiar przez co najmniej minutę na tej samej trasie."])
    if sample["interruptions"]:
        lines.extend(["", f'Przerwy w sesji lub śledzeniu — {sample["interruptions"]}. Do porównania płynności powtórz próbę bez przerw.'])
    if sample["p99_ms"]==250: lines.extend(["", "P99 osiągnął ostatni przedział histogramu. Rzeczywisty czas może być wyższy."])
    return "\n".join(lines)+"\n"


def report(serial):
    if not installed(serial): raise RuntimeError("Alpha 7.1 required.")
    pid=adb("-s",serial,"shell","pidof",APP)
    if not re.fullmatch(r"[1-9][0-9]*",pid): raise RuntimeError("Keep the game open.")
    raw=adb("-s",serial,"logcat","-d","--pid="+pid,"-v","raw","-e","BBU109_FRAMES")
    sample=read_counters(raw)
    if adb("-s",serial,"shell","pidof",APP)!=pid: raise RuntimeError("Session changed. Retry.")
    file=Path("BagaBoo-109-"+time.strftime("%Y%m%d-%H%M%S")+".json")
    base=file.stem
    counter=1
    while file.exists() or file.with_suffix(".md").exists():
        file=Path(base+"-"+str(counter)+".json")
        counter+=1
    with file.open("x",encoding="utf-8") as out:
        json.dump(sample,out,indent=2,allow_nan=False)
    with file.with_suffix(".md").open("x",encoding="utf-8") as out:
        out.write(interpret(sample))
    print("Last exported counters from current game process:",file,file.with_suffix(".md"))
    print("Gameplay sample %.1f s, p95 %d ms, p99 %d ms" %
          (sample["seconds"],sample["p95_ms"],sample["p99_ms"]))


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--serial",action="append")
    parser.add_argument("--install",type=Path,metavar="APK")
    parser.add_argument("--verify",type=Path,metavar="APK")
    parser.add_argument("--launch",action="store_true")
    parser.add_argument("--room",action="store_true")
    parser.add_argument("--workshop",help="Save the shared build board in a named slot on this host")
    parser.add_argument("--report",action="store_true")
    parser.add_argument("--preflight",type=Path,metavar="APK")
    parser.add_argument("--startup",action="store_true")
    args=parser.parse_args()
    if args.workshop is not None and (not args.room or not re.fullmatch(r"[a-zA-Z0-9_-]{1,32}",args.workshop)):
        parser.error("--workshop requires --room and 1-32 letters, digits, - or _")
    if args.preflight or args.startup:
        if args.install or args.launch or args.room or args.report or args.verify or (args.preflight and args.startup):
            parser.error("Use --preflight or --startup separately.")
        if args.preflight: verify(args.preflight)
        for serial in devices(args.serial):
            if args.preflight: preflight(serial,args.preflight)
            else: startup(serial)
        return
    if args.report:
        if args.install or args.launch or args.room or args.verify or len(args.serial or [])>1:
            parser.error("Use --report separately, with one headset.")
        report(devices(args.serial)[0])
        return
    if args.verify:
        verify(args.verify)
        print("Alpha 7.1 SHA-256 verified.")
    if not (args.install or args.launch or args.room):
        if not args.verify: parser.print_help()
        return
    if args.install: verify(args.install)
    selected=devices(args.serial)
    for serial in selected:
        if args.install: install(serial,args.install)
        if args.launch: launch(serial)
    if args.room:
        host=Path(__file__).resolve().parents[1]/"server"/"station.py"
        if not host.is_file(): raise RuntimeError("Use the repository copy with server/station.py.")
        if not all(installed(s) for s in selected): raise RuntimeError("Alpha 7.1 required on each headset.")
        with bridge(selected):
            print("Station > Crew & voice > Room over USB. Keep this window open. Ctrl+C to stop.",flush=True)
            command=[sys.executable,str(host),"--bind","127.0.0.1"]
            if args.workshop: command.extend(["--workshop",args.workshop])
            subprocess.run(command,check=True)


if __name__=="__main__":
    try: main()
    except KeyboardInterrupt: pass
    except (RuntimeError,ValueError,OSError,subprocess.SubprocessError) as exc:
        sys.exit(str(exc))
