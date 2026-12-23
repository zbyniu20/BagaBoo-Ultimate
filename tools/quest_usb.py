"""Install the private Alpha 3.0 or bridge its room. No admin PIN or microphone grant."""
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
EXPECTED = "5620a46d79204bc2e8b6404a01a1e1aefe46c9c190a672c8c39954c6d27e2630"
PORT = "tcp:18559"


def verify(path):
    if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest()!=EXPECTED:
        raise ValueError("File differs from the signed BagaBoo Ultimate 3.0.0-alpha.1 APK.")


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
    return bool(re.search(r"\bversionCode=106\b",info) and "versionName=3.0.0-alpha.1" in info)


def install(serial, apk):
    verify(apk)
    out=adb("-s",serial,"install","-r",str(apk.resolve()))
    if "Success" not in out or not installed(serial):
        raise RuntimeError("Could not verify the installed Alpha 3.0. Keep existing application data.")
    print("BagaBoo Ultimate Alpha 3.0 installed and version verified.")


def launch(serial):
    if not installed(serial): raise RuntimeError("Alpha 3.0 is missing.")
    out=adb("-s",serial,"shell","am","start","-W","-n",COMPONENT)
    if "Error" in out: raise RuntimeError("Android did not start GodotApp.")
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
        if "BBU106_FRAMES " not in line: continue
        try:
            row=json.loads(line.partition("BBU106_FRAMES ")[2])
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


def report(serial):
    if not installed(serial): raise RuntimeError("Alpha 3.0 required.")
    pid=adb("-s",serial,"shell","pidof",APP)
    if not re.fullmatch(r"[1-9][0-9]*",pid): raise RuntimeError("Keep the game open.")
    raw=adb("-s",serial,"logcat","-d","--pid="+pid,"-v","raw","-e","BBU106_FRAMES")
    sample=read_counters(raw)
    if adb("-s",serial,"shell","pidof",APP)!=pid: raise RuntimeError("Session changed. Retry.")
    file=Path("BagaBoo-106-"+time.strftime("%Y%m%d-%H%M%S")+".json")
    with file.open("x",encoding="utf-8") as out:
        json.dump(sample,out,indent=2,allow_nan=False)
    print("Last exported counters from current game process:",file)
    print("Gameplay sample %.1f s, p95 %d ms, p99 %d ms" %
          (sample["seconds"],sample["p95_ms"],sample["p99_ms"]))


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--serial",action="append")
    parser.add_argument("--install",type=Path,metavar="APK")
    parser.add_argument("--verify",type=Path,metavar="APK")
    parser.add_argument("--launch",action="store_true")
    parser.add_argument("--room",action="store_true")
    parser.add_argument("--report",action="store_true")
    args=parser.parse_args()
    if args.report:
        if args.install or args.launch or args.room or args.verify or len(args.serial or [])>1:
            parser.error("Use --report separately, with one headset.")
        report(devices(args.serial)[0])
        return
    if args.verify:
        verify(args.verify)
        print("Alpha 3.0 SHA-256 verified.")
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
        if not all(installed(s) for s in selected): raise RuntimeError("Alpha 3.0 required on each headset.")
        with bridge(selected):
            print("Station > Crew & voice > Room over USB. Keep this window open. Ctrl+C to stop.",flush=True)
            subprocess.run([sys.executable,str(host),"--bind","127.0.0.1"],check=True)


if __name__=="__main__":
    try: main()
    except KeyboardInterrupt: pass
    except (RuntimeError,ValueError,OSError,subprocess.SubprocessError) as exc:
        sys.exit(str(exc))
