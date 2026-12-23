"""Check the signed file, binary layout and decoded manifest from the same build."""
from pathlib import Path
import struct
import sys
import xml.etree.ElementTree as ET
from zipfile import ZipFile

apk=Path(sys.argv[1])
a="{http://schemas.android.com/apk/res/android}"
root=ET.parse(apk.parent/"manifest.xml").getroot()
app=root.find("application")
assert root.get(a+"versionCode")=="111" and root.get(a+"versionName")=="20.0.0-alpha.1"
assert root.get("package")=="com.zbyniu20.bagabooultimate"
assert app.get(a+"debuggable","false")=="false" and app.get(a+"allowBackup")=="false"
assert root.find("uses-sdk").get(a+"minSdkVersion")=="29"
assert root.find("uses-sdk").get(a+"targetSdkVersion")=="36"
assert root.find(f"uses-feature[@{a}name='android.hardware.vr.headtracking']").get(a+"required")=="true"
activity=app.find(f"activity[@{a}name='com.godot.game.GodotApp']")
assert activity.get(a+"exported")=="true"
assert any(f.find(f"action[@{a}name='android.intent.action.MAIN']") is not None
           and {"android.intent.category.LAUNCHER","com.oculus.intent.category.VR"}
           <= {cat.get(a+"name") for cat in f.findall("category")} for f in activity.findall("intent-filter"))
perms={p.get(a+"name") for p in root.findall("uses-permission")}
assert perms.isdisjoint({"android.permission.INTERNET","android.permission.RECORD_AUDIO"})
assert "org.khronos.openxr.permission.OPENXR" in perms
with ZipFile(apk) as archive:
    assert len(archive.namelist())==len(set(archive.namelist()))
    assert b"--xr_mode_openxr" in archive.read("assets/_cl_")
    libs=[f for f in archive.namelist() if f.endswith(".so")]
    assert len(libs)==3
    for lib in libs:
        assert lib.startswith("lib/arm64-v8a/")
        raw=archive.read(lib)
        assert raw[:6]==b"\x7fELF\x02\x01" and struct.unpack_from("<H",raw,18)[0]==183
        phoff=struct.unpack_from("<Q",raw,32)[0]
        size,count=struct.unpack_from("<HH",raw,54)
        loads=0
        for i in range(count):
            off=phoff+size*i
            if struct.unpack_from("<I",raw,off)[0]!=1: continue
            offset,vaddr=struct.unpack_from("<QQ",raw,off+8)
            align=struct.unpack_from("<Q",raw,off+48)[0]
            assert align>=16384 and (offset-vaddr)%16384==0,lib
            loads+=1
        assert loads
    sources=Path(__file__).resolve().parents[1]/"game"/"scripts"
    for script in sources.glob("*.gd"):
        assert "assets/scripts/"+script.name+"c" in archive.namelist(),script.name
    print("Release checks OK",root.get(a+"versionName"),len(libs),"ARM64 libraries, 16 KiB,",
          len(list(sources.glob("*.gd"))),"scripts and VR manifest")
