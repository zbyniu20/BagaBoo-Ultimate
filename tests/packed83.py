"""Run the exported bytecode on desktop Godot with the matching Linux plugins.
The APK stays untouched. This does not start Android, its microphone or OpenXR."""
from pathlib import Path
import tempfile,subprocess,sys,zipfile,os
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
import rtc83,xr66
solo=sys.argv[2:]==["--solo101"]
with tempfile.TemporaryDirectory() as work:
    root=Path(work)
    env=dict(os.environ,XDG_DATA_HOME=work)
    path=root/"game.zip"
    if not solo: rtc83.validate(os.environ["BBU_RTC_ZIP"])
    (root/"project.godot").touch()
    xr66.install(root,Path(os.environ["BBU_XR_VENDORS_ZIP"]).read_bytes())
    if not solo:
        with zipfile.ZipFile(os.environ["BBU_RTC_ZIP"]) as z:
            lib="libwebrtc_native.linux.template_debug.x86_64.so"
            target=root/"addons/webrtc"/lib
            target.parent.mkdir(exist_ok=True,parents=True)
            target.write_bytes(z.read("addons/webrtc_native/lib/"+lib))
    with zipfile.ZipFile(sys.argv[1]) as apk,zipfile.ZipFile(path,"w") as pack:
        for entry in apk.namelist():
            if entry.startswith("assets/") and not entry.endswith("/"):
                pack.writestr(entry[7:],apk.read(entry))
    suites=("save29","first_install") if solo else ("guards84","room82","itch82","speech83","pass100","variety166","layout140","visitor155")
    for suite in suites+("motion101","arrival101","mastery101","midnight101","reader101","courier101","heist101"):
        script=Path(__file__).with_name(suite+".gd").resolve()
        result=subprocess.run(["godot","--headless","--xr-mode","off","--main-pack",path,"--script",script],env=env,cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=80,text=True)
        print(result.stdout[-1600:])
        if result.returncode or any(t in result.stdout for t in ("ERROR:","FAIL ","leaked at exit")):sys.exit(1)
