"""Interrupt real Godot processes during two file operations. Linux, local temp only."""
import ctypes, json, os, select, signal, struct, subprocess, sys, tempfile
from pathlib import Path
src=Path(__file__).with_suffix('.gd').resolve()
with tempfile.TemporaryDirectory() as folder:
    root=Path(folder)
    env=dict(os.environ,XDG_DATA_HOME=folder,BBU_KILL_TEST="isolated")
    path=root/"state.json"
    def launch(mode):
        return subprocess.Popen(["godot","--headless","--xr-mode","off","--path",sys.argv[1],"--script",str(src),"--",mode,str(path)],env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    def run(mode):
        p=launch(mode)
        out=p.communicate(timeout=18)[0].decode()
        assert p.returncode==0 and "ERROR:" not in out,out[-500:]
        if mode=="check": print(out.strip().splitlines()[-1])
    run("seed")
    lib=ctypes.CDLL(None)
    for mask,name in [(2,b"state.json.new"),(8,b"state.json.new"),(2,b"state.json.reserve.tmp")]:
        fd=lib.inotify_init1(os.O_CLOEXEC)
        assert lib.inotify_add_watch(fd,os.fsencode(root),mask)>=0
        p=launch("write")
        try:
            while True:
                assert select.select([fd],[],[],15)[0],"missing save event"
                block=os.read(fd,32768)
                if name+b"\x00" in block:
                    p.kill()
                    break
            p.communicate(timeout=8)
            assert p.returncode==-signal.SIGKILL
            print("SIGKILL",mask,name.decode())
        finally:
            os.close(fd)
            if p.poll() is None: p.kill();p.wait()
        run("check")
    row=json.loads(path.read_text())
    row["garage"][3]={}
    path.write_text(json.dumps(row))
    run("check")
    for f in root.glob("state.json*"): f.unlink()
    interrupted=root/"state.json.reserve.tmp"
    interrupted.write_text("{")
    run("broken")
    assert not path.exists() and interrupted.read_text()=="{"
    print("PERSISTENCE101 OK")
