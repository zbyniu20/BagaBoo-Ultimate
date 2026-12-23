"""Run two private test scenes, never contacting vendor services."""
from pathlib import Path
import os, socket, subprocess, sys, tempfile

script=Path(__file__).with_suffix(".gd").resolve()
for ending in ("0","1"):
    with tempfile.TemporaryDirectory() as work:
        with socket.socket(type=socket.SOCK_DGRAM) as a, socket.socket(type=socket.SOCK_DGRAM) as b:
            for sock in (a,b):
                sock.bind(("127.0.0.1",0))
            ports=[str(sock.getsockname()[1]) for sock in (a,b)]
        procs=[]
        try:
            for side in ("1","2"):
                procs.append(subprocess.Popen(["godot","--headless","--path",sys.argv[1],"--xr-mode","off","--script",script,
                    "--",side,*ports,ending],env=dict(os.environ,XDG_DATA_HOME=str(Path(work)/side)),
                    stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True))
            for p in procs:
                output,_=p.communicate(timeout=50)
                print(output[-900:])
                if p.returncode or "ERROR" in output or "result 0" not in output or "leaked at exit" in output:
                    raise RuntimeError("Two-client story did not finish")
        finally:
            for p in procs:
                if p.poll() is None: p.kill()
                p.wait()
