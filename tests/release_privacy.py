"""Check the signed package and tracked changes without dumping secrets."""
from pathlib import Path
import hashlib
import re
import subprocess
import sys
import zipfile
import xml.etree.ElementTree as ET

apk=Path(sys.argv[1])
ns="{http://schemas.android.com/apk/res/android}"
root=ET.parse(apk.parent/"manifest.xml")
perms={p.get(ns+"name") for p in root.findall("uses-permission")}
assert perms=={"org.khronos.openxr.permission.OPENXR","org.khronos.openxr.permission.OPENXR_SYSTEM","com.oculus.permission.BODY_TRACKING","com.oculus.permission.HAND_TRACKING"}
assert not root.findall(".//intent-filter/data")
assert root.find("application").get(ns+"allowBackup")=="false"
private=re.compile(rb"-----BEGIN (?:[A-Z]+ )?PRIVATE KEY-----|gh[pousr]_[a-zA-Z0-9]{30,}|github_pat_[A-Za-z0-9_]{40,}|AKIA[A-Z0-9]{16}|(?:client_secret|app_secret)\s*[:=]\s*['\"][^'\"]{8,}",re.I)
bad_suffix=(".jks",".keystore",".pass",".pfx",".pem",".sqlite3",".db",".log",".env",".p12",".key")
def check(name,data):
    if name=="lib/arm64-v8a/libgodot_android.so":
        # Exact upstream 4.8 release engine contains seven PEM parser delimiters.
        assert hashlib.sha256(data).hexdigest()=="88342dc5fa3777b2b00c0445f48b8a689dc1b7caa404dd12b41276473e2c53d7"
        assert not re.search(rb"PRIVATE KEY-----[\r\n]+[a-zA-Z0-9+/]{40}",data)
        return
    if name.lower().endswith(bad_suffix) or private.search(data):
        raise SystemExit("Private material suspected. Inspect locally.")
with zipfile.ZipFile(apk) as z:
    names=z.namelist()
    assert not any("lab_access" in n or "/tests/" in n or "BagaAge" in n for n in names)
    assert all("assets/scripts/"+s+".gdc" in names for s in ("access","room","voice","quay","episodes","phrases"))
    for n in names:
        data=z.read(n)
        check(n,data)
        if n.endswith(".dex"):
            assert not any(key in data for key in (b"Lhorizon/platform/useragecategory/",b"Lcom/epicgames/eos/",b"Lgame/bagaboo/horizon/"))
paths=subprocess.check_output(["git","diff","--name-only",sys.argv[2],"--"]).decode().splitlines()
for name in paths:
    if Path(name).is_file(): check(name,Path(name).read_bytes())
print("Manifest, no deep links, SDK and test exclusions, signature patterns OK",len(names),"archive paths and",len(paths),"tracked changes")
