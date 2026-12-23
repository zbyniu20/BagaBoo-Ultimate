"""Create the private PC kit from a verified APK. No signing material or profiles."""
from pathlib import Path
from importlib.metadata import distribution
from zipfile import ZipFile, ZIP_DEFLATED, ZIP_STORED
import sys
import quest_usb

ROOT=Path(__file__).resolve().parents[1]
NAME="BagaBoo-Ultimate-Quest-7.1.0-alpha.1.apk"

def pack(apk,dest):
    quest_usb.verify(apk)
    dist=distribution("websockets")
    if dist.version!="16.0": raise RuntimeError("Install server/requirements.txt")
    with ZipFile(dest,"x",compression=ZIP_DEFLATED) as kit:
        kit.write(apk,NAME,compress_type=ZIP_STORED)
        kit.write(ROOT/"tools/quest_usb.py","tools/quest_usb.py")
        kit.write(ROOT/"docs/QUEST_USB.md","START.md")
        for item in ["playground","blackout","convoy","harbor","profiles","relay","station","invitations"]:
            kit.write(ROOT/f"server/{item}.py",f"server/{item}.py")
        # Pure Python fallback works without native modules or an online pip install.
        for f in dist.files:
            rel=str(f)
            if rel.startswith("websockets/") and rel.endswith(".py") and ".." not in f.parts:
                kit.write(dist.locate_file(f),"server/"+rel)
            elif rel.endswith(".dist-info/licenses/LICENSE"):
                kit.write(dist.locate_file(f),"server/websockets/LICENSE")
        assert "server/websockets/LICENSE" in kit.namelist()
        kit.writestr("SHA256.txt",quest_usb.EXPECTED+"  "+NAME+"\n")
        for key,arg in (("1-Sprawdz","--verify "+NAME),("2-Instaluj","--install "+NAME+" --launch"),
                        ("3-Pokoj","--room"),("3b-Budowa","--room --workshop Port"),("4-Raport","--report"),("1b-Quest","--preflight "+NAME),("5-Start-VR","--startup")):
            kit.writestr(key+".cmd",(
                '@echo off\ncd /d "%~dp0"\nwhere py >nul 2>nul\nif errorlevel 1 (\n'
                '  python tools\\quest_usb.py '+arg+'\n) else (\n'
                '  py -3 tools\\quest_usb.py '+arg+'\n)\npause\n').replace("\n","\r\n"))
            kit.writestr(key+".sh",'#!/bin/sh\nset -eu\ncd "$(dirname "$0")"\nexec python3 tools/quest_usb.py '+arg+'\n')
    with ZipFile(dest) as finished:
        assert finished.testzip() is None
        print(len(finished.namelist()),"entries, ZIP checked",dest.stat().st_size,"bytes")

if __name__=="__main__":
    pack(Path(sys.argv[1]),Path(sys.argv[2]))
