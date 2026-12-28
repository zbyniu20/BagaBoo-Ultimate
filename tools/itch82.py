"""Prepare a standalone itch.io source tree. No export, SDK download, account login or signing."""
from pathlib import Path
import argparse
import os, json
import re
import shutil
import struct

ROOT=Path(__file__).resolve().parents[1]
PACKAGE="com.zbyniu20.bagabooultimate.itch"
VERSION="166.0.0-test.1"
CODE=266
TITLE="BagaBoo Ultimate Itch"
def replace(path,key,value):
    before=path.read_text()
    after,n=re.subn("^"+re.escape(key)+"=.*$",key+"="+value,before,flags=re.M)
    if n!=1:
        raise ValueError("Unexpected preset field "+key)
    path.write_text(after)

def stage(folder,native=None,rtc_zip=None):
    dst=Path(folder).resolve()
    if dst.exists() or dst.is_relative_to(ROOT/"game") or dst.is_relative_to(ROOT/"integrations"):
        raise ValueError("Use a fresh destination outside game and integrations")
    dst.mkdir(mode=0o700,parents=True)
    try:
        for directory in ("assets","scripts","i18n","scenes"):
            source=ROOT/"game"/directory
            for file in source.rglob("*"):
                if file.is_symlink() or file.name.startswith(".") or file.suffix.lower() in {".jks",".p12",".key",".keystore",".apk",".log",".pass",".env",".pem",".db",".sqlite3"}:
                    raise ValueError("Unexpected game file")
            shutil.copytree(source,dst/directory,ignore=shutil.ignore_patterns("station_bank.res"))
        for name in ("openxr_action_map.tres","export_presets.cfg","project.godot"):
            shutil.copyfile(ROOT/"game"/name,dst/name)
        (dst/"itch").mkdir()
        for name in ("account","entry","room","signal82","proof","speech83","vault83"):
            shutil.copyfile(ROOT/"integrations/itch"/(name+".gd"),dst/"itch"/(name+".gd"))
        replace(dst/"scripts/release99.gd","const CODE",str(CODE))
        url=os.environ.get("BBU_FEED99","")
        public=os.environ.get("BBU_PUBLIC99","")
        if url or public:
            if not re.fullmatch(r"https://[a-z0-9.-]+/[a-zA-Z0-9_./-]+",url):
                raise ValueError("Invalid release channel")
            key=Path(public).read_text().strip()
            if not re.fullmatch(r"-----BEGIN PUBLIC KEY-----[A-Za-z0-9+/=\n]+-----END PUBLIC KEY-----",key):
                raise ValueError("Expected an RSA public key")
            script=dst/"scripts/release99.gd"
            script.write_text(script.read_text().replace('var endpoint=""','var endpoint='+json.dumps(url)).replace('var key=""','var key='+json.dumps(key)))
        scene=dst/"scenes/station.tscn"
        text=scene.read_text()
        if text.count("res://scripts/director.gd")!=1:
            raise ValueError("Unexpected startup scene")
        scene.write_text(text.replace("res://scripts/director.gd","res://itch/entry.gd"))
        for key,value in {"config/name":TITLE,"config/version":VERSION}.items():
            replace(dst/"project.godot",key,'"'+value+'"')
        for key,value in {"version/code":str(CODE),"version/name":'"'+VERSION+'"',"package/unique_name":'"'+PACKAGE+'"',"package/name":'"'+TITLE+'"',"permissions/internet":"true","permissions/record_audio":"false","package/signed":"false"}.items():
            replace(dst/"export_presets.cfg",key,value)
        if rtc_zip:
            from rtc83 import install
            install(dst,rtc_zip)
            replace(dst/"export_presets.cfg","permissions/record_audio","true")
            replace(dst/"project.godot","driver/enable_input","true")
        elif native:
            # Operator supplies a trusted build and the accompanying licence notices.
            native=Path(native)
            lib=native/"libwebrtc_native.android.template_release.arm64.so"
            data=lib.read_bytes()
            if data[:6]!=b"\x7fELF\x02\x01" or struct.unpack_from("<H",data,18)[0]!=183 or b"webrtc_extension_init" not in data:
                raise ValueError("Expected WebRTC ARM64 extension")
            notices=(native/"NOTICES.txt").read_text()
            if len(notices)<128: raise ValueError("Missing WebRTC notices")
            target=dst/"addons/webrtc"
            target.mkdir(parents=True)
            shutil.copyfile(lib,target/lib.name)
            (target/"webrtc.gdextension").write_text('[configuration]\nentry_symbol = "webrtc_extension_init"\ncompatibility_minimum = "4.3"\n[libraries]\nandroid.release.arm64 = "res://addons/webrtc/'+lib.name+'"\n')
            (dst/"i18n/webrtc-notices.txt").write_text(notices)
    except Exception:
        shutil.rmtree(dst)
        raise
    print("ITCH166",PACKAGE,CODE,VERSION,"LAN + WebRTC + voice" if rtc_zip else "LAN + WebRTC" if native else "LAN")

if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("destination",type=Path)
    cli.add_argument("--webrtc-dir",type=Path)
    cli.add_argument("--rtc-zip",type=Path)
    args=cli.parse_args()
    stage(args.destination,args.webrtc_dir,args.rtc_zip)
