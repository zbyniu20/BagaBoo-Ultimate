"""Run packaged launchers with a synthetic USB shell, never on a connected device."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile


def probe(kit):
    with tempfile.TemporaryDirectory(prefix="quest smoke ") as tmp:
        root=Path(tmp)
        with zipfile.ZipFile(kit) as z:
            assert all(not Path(f).is_absolute() and ".." not in Path(f).parts for f in z.namelist())
            z.extractall(root)
        assert not list(root.glob("3*"))
        for stem in ("1-Sprawdz","1b-Quest","2-Instaluj","4-Raport","5-Start-VR"):
            cmd=(root/(stem+".cmd")).read_text().replace(chr(92),"/")
            args=(root/(stem+".sh")).read_text().split("tools/quest_usb.py ")[1].strip()
            assert "tools/quest_usb.py "+args in cmd,stem
        # An allowlist makes any unexpected command, including uninstall, fail.
        binary=root/"sandbox"/"platform-tools"/"adb"
        binary.parent.mkdir(parents=True)
        binary.write_text("""#!/usr/bin/env python3
from pathlib import Path
import sys
args=sys.argv[1:]
if args==['devices']:
    print('List of devices attached\\nMOCK device')
    sys.exit(0)
assert args[:2]==['-s','MOCK']
args=args[2:]
p=Path('installed')
if args[:2]==['install','-r']:
    assert len(args)==3 and Path(args[2]).is_file()
    p.write_text('ok')
    print('Success')
elif args[0]=='logcat':
    assert '--pid=5555' in args
    print('PRIVATE\\nBBU110_XR\\nBBU110_READY')
else:
    response={
        'shell getprop ro.product.model':'Meta Quest 3S',
        'shell getprop ro.build.version.sdk':'35',
        'shell getprop ro.product.cpu.abilist':'arm64-v8a',
        'shell df -k /data':'/data 800000 200000 600000 25% /data',
        'shell dumpsys package com.zbyniu20.bagabooultimate':('versionCode=110 versionName=13.0.0-alpha.1' if p.exists() else ''),
        'shell am start -W -n com.zbyniu20.bagabooultimate/com.godot.game.GodotApp':'Status: ok',
        'shell pidof com.zbyniu20.bagabooultimate':'5555',
    }
    print(response[' '.join(args)])
""")
        binary.chmod(0o700)
        # PATH contains only the interpreter we selected. No fallback to a real ADB.
        (root/"python3").symlink_to(sys.executable)
        env=dict(PATH=str(root),ANDROID_HOME=str(root/"sandbox"),PYTHONNOUSERSITE="1")
        shell=shutil.which("sh")
        def run(stem,success=True):
            result=subprocess.run([shell,stem+".sh"],cwd=root,env=env,capture_output=True,text=True,timeout=35)
            assert (result.returncode==0)==success,(stem,result.stderr)
            assert "PRIVATE" not in result.stdout+result.stderr
            return result.stdout
        # The packaged shell launchers use dirname. It runs only in the temporary sandbox.
        (root/"dirname").symlink_to(shutil.which("dirname"))
        run("1-Sprawdz")
        assert "first installation" in run("1b-Quest")
        assert not (root/"installed").exists()
        assert "Process present" in run("2-Instaluj")
        assert "update" in run("1b-Quest")
        assert "Startup signals found" in run("5-Start-VR")
        (root/"installed").unlink()
        apk,=root.glob("*.apk")
        with apk.open("ab") as out: out.write(b"changed")
        run("2-Instaluj",False)
        assert not (root/"installed").exists()
        print("USB kit mock OK: path with spaces, launcher parity, check, install -r, boot markers, update, tamper rejection")


if __name__=="__main__":
    probe(sys.argv[1])
