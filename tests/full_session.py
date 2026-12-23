import os
from network import Station, serve, asyncio, pathlib, sys

async def run(n):
    os.environ["ALSA_CONFIG_PATH"]=str(pathlib.Path(__file__).with_name("silent-alsa.conf").resolve())
    session=Station("383493", True)
    async with serve(session.session,"127.0.0.1",18559,compression=None,max_size=1024):
        stream=asyncio.create_task(session.snapshots())
        tasks=[]
        try:
            for i in range(n):
                tasks.append(await asyncio.create_subprocess_exec("godot","--verbose","--display-driver","headless","--audio-driver","ALSA","--xr-mode","off","--path","game",
                    "--script",str(pathlib.Path("tests/full_peer.gd").resolve()),"--",str(n),session.room,
                    stdout=asyncio.subprocess.PIPE,stderr=asyncio.subprocess.STDOUT))
            outputs=await asyncio.wait_for(asyncio.gather(*(t.communicate() for t in tasks)),65)
            wrong=[output[-1850:] for t,(output,_) in zip(tasks,outputs) if t.returncode or b"ERROR" in output or b"synced" not in output or b"leaked" in output]
            print(n,"full scenes,",len(wrong),"errors",wrong[:2])
            assert not wrong
        finally:
            stream.cancel()
            for t in tasks:
                if t.returncode is None: t.kill()
            await asyncio.gather(*(t.wait() for t in tasks))

if __name__=="__main__": asyncio.run(run(int(sys.argv[1])))
