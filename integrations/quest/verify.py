"""Read the actual APK. Reject unexpected permissions, build identity and ABI."""
import argparse, json, os, re, subprocess, sys, zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
from prepare import require, PROFILE, DIAG, validate_meta, arm64, Blocked, private, validate, unique, cloud_key, BACKUPS

NS="{http://schemas.android.com/apk/res/android}"
def check_manifest(root,online,voice,diagnostic=False,cloud=False):
    require(not cloud or online,"cloud requires online")
    require(not (online and diagnostic),"conflicting profiles")
    variant=DIAG if diagnostic else PROFILE if online else dict(code=111,version="20.0.0-alpha.1")
    require(not voice or online,"solo voice")
    require(root.get("package")==PROFILE["package"],"package")
    require(root.get(NS+"versionCode")==str(variant["code"]),"code")
    require(root.get(NS+"versionName")== variant["version"],"version")
    app=root.find("application")
    require(app is not None and app.get(NS+"allowBackup")==str(bool(cloud)).lower() and app.get(NS+"debuggable","false")=="false","backup/debug")
    if cloud:
        require(app.get(NS+"fullBackupContent") and app.get(NS+"dataExtractionRules")
                and not app.get(NS+"backupAgent"),"restricted cloud manifest")
    require(not root.findall(".//intent-filter/data"),"unexpected link")
    expected={"org.khronos.openxr.permission.OPENXR","org.khronos.openxr.permission.OPENXR_SYSTEM"}
    expected.update({"com.oculus.permission.HAND_TRACKING","com.oculus.permission.BODY_TRACKING"})
    for feature in ("com.oculus.software.body_tracking","oculus.software.handtracking"):
        items=[x for x in root.findall("uses-feature") if x.get(NS+"name")==feature]
        require(len(items)==1 and items[0].get(NS+"required")=="false","optional tracking")
    if online or diagnostic: expected.add("android.permission.INTERNET")
    if voice: expected.add("android.permission.RECORD_AUDIO")
    require({x.get(NS+"name") for x in root if x.tag.startswith("uses-permission")}==expected,"permissions")
    plugins=[(x.get(NS+"name"),x.get(NS+"value")) for x in app.findall("meta-data") if (x.get(NS+"name") or "").startswith("org.godotengine.plugin.")]
    name="BagaProbe" if diagnostic else "BagaQuest"
    expected=[("org.godotengine.plugin.v2."+name,"game.bagaboo.quest."+name)] if diagnostic or online else []
    require(plugins==expected,"plugin metadata")
    require(root.find("uses-feature[@%s='android.hardware.vr.headtracking']"%(NS+"name")) is not None,"head tracking")
    require(root.find(".//category[@%s='com.oculus.intent.category.VR']"%(NS+"name")) is not None,"VR intent")
    require(any(x.get(NS+"name")=="com.oculus.supportedDevices" and x.get(NS+"value")=="quest3|quest3s" for x in app.findall("meta-data")),"Quest targets")

def tool(name,*args):
    base=Path(os.environ["ANDROID_HOME"])
    prog=base/("cmdline-tools/latest/bin" if name=="apkanalyzer" else "build-tools/36.1.0")/name
    return subprocess.run([prog,*args],capture_output=True,check=True).stdout

def cert(path):
    match=re.findall(rb"Signer #\d+ certificate SHA-256 digest: ([0-9a-f]{64})",tool("apksigner","verify","--print-certs",path))
    require(len(match)==1,"signer")
    return match[0]

def tree(node):
    return node.tag,dict(node.attrib),[tree(child) for child in node]

def backup_rules(path,root):
    dump=tool("aapt2","dump","resources",path).decode()
    for attr,name in zip(("fullBackupContent","dataExtractionRules"),BACKUPS):
        ref=root.find("application").get(NS+attr)
        match=re.search(r"resource (0x[0-9a-fA-F]+) (?:[\w.]+:)?xml/"+name+r"\b",dump)
        require(match and ref in ("@xml/"+name,"@ref/"+match[1],"@"+match[1]),"backup resource reference")
        rules=tool("apkanalyzer","resources","xml","--file","res/xml/"+name+".xml",path)
        require(tree(ET.fromstring(rules))==tree(ET.fromstring(BACKUPS[name])),"backup allowlist")

def inspect(path,voice=False,review=None,meta=None,cloud=None):
    diagnostic=bool(meta)
    online=bool(review)
    manifest=ET.fromstring(tool("apkanalyzer","manifest","print",path))
    check_manifest(manifest,online,voice,diagnostic,bool(cloud))
    if cloud: backup_rules(path,manifest)
    tool("zipalign","-c","-P","16","4",path)
    with zipfile.ZipFile(path) as z:
        names=z.namelist()
        for module in ("arrival","signal_party","shift24","tour24","night24","field26","yard26"):
            require((f"assets/quest/{module}.gdc" in names)==online,"private group runtime")
        require(not any(n.startswith(("assets/tests/","assets/tools/")) or "party23.gd" in n for n in names),"test data")
        require(len(names)==len(set(names)),"duplicate archive entries")
        require(not any(n.lower().endswith((".keystore",".jks",".p12",".pem",".key",".env",".client.json",".deployment.json")) or "lab_access" in n for n in names),"private material")
        libs={x for x in names if x.endswith(".so")}
        require(libs and all(x.startswith("lib/arm64-v8a/") and arm64(z.read(x)) for x in libs),"ELF")
        require("lib/arm64-v8a/libgodotopenxrvendors.so" in libs,"OpenXR Vendors arm64")
        require(any("openxr_loader" in x for x in libs),"OpenXR")
        require(("lib/arm64-v8a/libovrplatformloader.so" in libs)==(online or diagnostic),"platform")
        require(("lib/arm64-v8a/libbagaprobe.so" in libs)==diagnostic,"probe")
        for lib in ("libbagaquest.so","libEOSSDK.so"):
            require(("lib/arm64-v8a/"+lib in libs)==online,"native plugin")
        dex=b"".join(z.read(n) for n in names if n.endswith(".dex"))
        require((b"Lgame/bagaboo/quest/BagaQuest;" in dex)==online,"plugin bytecode")
        require(("assets/quest.json" in names)==online,"client data")
        require((b"Lgame/bagaboo/quest/BagaProbe;" in dex)==diagnostic,"diagnostic DEX")
        require(("assets/probe.txt" in names)==diagnostic,"probe configuration")
        if diagnostic:
            cfg=private(meta)
            validate_meta(cfg)
            require(z.read("assets/probe.txt").decode()==cfg["META_APP_ID"],"probe app mismatch")
            require(b"Lcom/epicgames/eos/" not in dex,"unexpected SDK")
        if diagnostic or online:
            require(any(n.startswith("assets/quest/entry.") for n in names),"runtime")
        if online:
            cfg=json.loads(z.read("assets/quest.json"),object_pairs_hook=unique)
            require(cfg.pop("VOICE") is voice,"voice flag")
            name=cfg.pop("EOS_JAVA_CLASS")
            require(("L"+name.replace(".","/")+";").encode() in dex,"EOS Java")
            if cloud:
                require(cfg.pop("PDS_KEY")==cloud_key(cloud,cfg["EOS_DEPLOYMENT_ID"]),"cloud config mismatch")
            validate(cfg,private(review),voice,cloud=cloud)
            require(any(n.startswith("assets/quest/entry.") for n in names),"runtime")
    return cert(path)

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("solo")
    p.add_argument("--diagnostic")
    p.add_argument("--meta")
    p.add_argument("--online")
    p.add_argument("--review")
    p.add_argument("--cloud-file")
    p.add_argument("--voice",action="store_true")
    args=p.parse_args()
    try:
        require(bool(args.online)==bool(args.review) and (args.online or not args.voice),"review and online APK required together")
        require(bool(args.diagnostic)==bool(args.meta),"diagnostic and Meta file required together")
        require(not args.cloud_file or args.online,"online profile required")
        reference=inspect(args.solo)
        if args.diagnostic: require(inspect(args.diagnostic,meta=args.meta)==reference,"diagnostic certificate mismatch")
        if args.online: require(inspect(args.online,args.voice,args.review,cloud=args.cloud_file)==reference,"signing certificate mismatch")
        print("PASS signed APK 111", str(DIAG["code"]) if args.diagnostic else "", str(PROFILE["code"]) if args.online else "")
    except Blocked as e: print("BLOCKED:",e);sys.exit(2)
    except Exception: print("BLOCKED: archive, Android tools or signature");sys.exit(2)
