import os, time
from tempfile import TemporaryDirectory
from network import Station, serve, asyncio, pathlib, sys

async def run(n,script="full_peer.gd"):
    os.environ["ALSA_CONFIG_PATH"]=str(pathlib.Path(__file__).with_name("silent-alsa.conf").resolve())
    sandbox=TemporaryDirectory(prefix="station-test-")
    project=os.environ.get("STATION_QA_ASSETS","game")
    session=Station("383493", True)
    async with serve(session.session,"127.0.0.1",18559,compression=None,max_size=1024):
        stream=asyncio.create_task(session.snapshots())
        started=time.monotonic()
        tasks=[]
        try:
            for i in range(n):
                tasks.append(await asyncio.create_subprocess_exec("godot","--verbose","--max-fps","30","--audio-output-latency","60","--display-driver","headless","--audio-driver",os.environ.get("STATION_QA_AUDIO","ALSA"),"--xr-mode","off","--path",project,
                    "--script",str(pathlib.Path("tests",script).resolve()),"--",str(n),session.room,sandbox.name,
                    env=dict(os.environ,XDG_DATA_HOME=str(pathlib.Path(sandbox.name)/str(i))),stdout=asyncio.subprocess.PIPE,stderr=asyncio.subprocess.STDOUT))
                await asyncio.sleep(.32 if n>4 else .075)
                if (i+1)%5==0:
                    print("spawn",i+1,"active",len(session.guests),"after",round(time.monotonic()-started,2),flush=True)
            outputs=await asyncio.wait_for(asyncio.gather(*(t.communicate() for t in tasks)),65)
            done=b"released WAV after " if script=="traffic.gd" else b"cleanup complete"
            wrong=[output[-1850:] for t,(output,_) in zip(tasks,outputs) if t.returncode or b"ERROR" in output or done not in output or b"synced" not in output or b"leaked" in output]
            for i,(out,_) in enumerate(outputs):
                if tasks[i].returncode not in [0,2]:
                    print("crash",i+1,tasks[i].returncode,out[-1800:],flush=True)
                for line in out.splitlines():
                    if line.startswith((b"synced",b"timeout",b"ERROR",b"ghosts",b"released WAV",b"cleanup complete")):
                        print("client",i+1,line[:160].decode(errors="replace"))
            print(n,"full scenes,",len(wrong),"errors",wrong[:2])
            assert not wrong
        finally:
            stream.cancel()
            for t in tasks:
                if t.returncode is None: t.kill()
            await asyncio.gather(*(t.wait() for t in tasks))
            sandbox.cleanup()

if __name__=="__main__": asyncio.run(run(int(sys.argv[1]),*sys.argv[2:]))
