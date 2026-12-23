"""Test the PC kit without global site-packages, hardware, pip or external hosts."""
import os
from pathlib import Path
import tempfile
import subprocess
import sys
import zipfile

with tempfile.TemporaryDirectory() as work:
    root=Path(work)
    with zipfile.ZipFile(sys.argv[1]) as archive:
        assert all(not Path(f).is_absolute() and ".." not in Path(f).parts for f in archive.namelist())
        assert not any(f.endswith((".key",".pem",".pass",".p12",".sqlite3",".jks")) for f in archive.namelist())
        archive.extractall(root)
    env=dict(os.environ,PYTHONPATH="",PYTHONNOUSERSITE="1")
    apk,=root.glob("*.apk")
    subprocess.run([sys.executable,"-S","tools/quest_usb.py","--verify",apk.name],env=env,cwd=root,check=True)
    subprocess.run(["sh","1-Sprawdz.sh"],env=env,cwd=root,check=True)
    # Bind an ephemeral local port instead of interfering with another test room.
    subprocess.run([sys.executable,"-S","-c",'''
import asyncio, json, pathlib
from station import Station, serve
from websockets.asyncio.client import connect
import websockets
assert pathlib.Path(websockets.__file__).resolve().is_relative_to(pathlib.Path.cwd())
async def run():
    room=Station("938123",True,"profiles.sqlite3")
    async with serve(room.session,"127.0.0.1",0) as listener:
        url="ws://127.0.0.1:"+str(listener.sockets[0].getsockname()[1])
        async with connect(url) as first,connect(url) as second:
            for n,ws in enumerate([first,second],1):
                await ws.send(json.dumps(["hello",3,room.room,""]))
                assert json.loads(await ws.recv())[:2]==["welcome",n]
            await first.send(json.dumps(["pose",2,0,0,0,0,1.6,0,-.3,1,0,.3,1,0,0,0]))
            await first.send(json.dumps(["invite_level",2,2]))
            assert json.loads(await first.recv())==["offer_sent",2,1]
            await second.send(json.dumps(["answer_level",1,True]))
            assert json.loads(await second.recv())==["join_level",1,2,""]
    room.store.db.close()
asyncio.run(run())
print("Offline kit server accepted two clients and joined a level")
'''],env=env,cwd=root/"server",check=True,timeout=18)
