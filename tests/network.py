"""Start real Godot client processes using the game transport on loopback."""
import asyncio, pathlib, sys
from websockets.asyncio.server import serve
from websockets.asyncio.client import connect
from websockets.exceptions import ConnectionClosed
import json
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]/"server"))
from station import Station, ADMIN


async def test(n):
    server=Station("524601",True)
    async with serve(server.session,"127.0.0.1",0,max_size=1024,compression=None) as handle:
        port=handle.sockets[0].getsockname()[1]
        async def proc(count):
            return await asyncio.create_subprocess_exec("godot","--headless","--xr-mode","off","--path","game",
                "--script",str(pathlib.Path("tests/peer.gd").resolve()),"--",str(count),str(port),server.room,
                stdout=asyncio.subprocess.PIPE,stderr=asyncio.subprocess.STDOUT)
        clients=[await proc(n) for _ in range(n)]
        try:
            async with asyncio.timeout(35):
                while len(server.guests)<n or not all(g.solved=={6} and g.pose for g in server.guests.values()):
                    if any(c.returncode is not None for c in clients):
                        raise RuntimeError([await c.stdout.read() for c in clients if c.returncode is not None][:2])
                    await asyncio.sleep(.05)
            assert len({g.code for g in server.guests.values()})==n
            if n==30:
                excess=await proc(0)
                data=await excess.communicate()
                assert excess.returncode==0 and b"4002" in data[0],data
                print("31st client rejected")
            stream=asyncio.create_task(server.snapshots())
            output=await asyncio.gather(*(c.communicate() for c in clients))
            stream.cancel()
            for c,(raw,_) in zip(clients,output):
                assert c.returncode==0 and b"concert 1" in raw and b"ERROR" not in raw,raw
            print(n,"Godot processes • unique locks, poses, denied admin, common concert OK")
        finally:
            for c in clients:
                if c.returncode is None: c.kill()
            await asyncio.gather(*(c.wait() for c in clients))

async def roles():
    server=Station("123456",True)
    async with serve(server.session,"127.0.0.1",0) as listener:
        url="ws://127.0.0.1:"+str(listener.sockets[0].getsockname()[1])
        async with connect(url) as first,connect(url) as second:
            async def req(client,*parts):
                await client.send(json.dumps(parts))
                return json.loads(await client.recv())
            for c in first,second:
                assert (await req(c,'hello',2,'123456'))[0]=='welcome'
            assert await req(second,"pair",ADMIN)==["role",""]
            assert await req(second,"kick",1)==["denied"]
            pin=server.issue()
            assert await req(first,"pair",pin)==["role",ADMIN]
            assert await req(second,"pair",pin)==["role",""]
            assert await req(first,"giant")==["powers",True,False,False]
            assert await req(first,"hidden")==["powers",True,True,False]
            assert len(server.snapshot()[-1])==1
            assert await req(first,"sprint")==["powers",True,True,True]
            await first.send(json.dumps(["kick",2]))
            await asyncio.wait_for(second.wait_closed(),3)
            assert second.close_code==4003
        await asyncio.sleep(.05)
        assert not server.admin and not server.pin
        async with connect(url) as c:
            await req(c,'hello',2,'123456')
            assert await req(c,'pair',pin)==['role','']
    print("Sole admin, powers, kick, PIN replay rejected")

async def main():
    await roles()
    for n in (2,4,30): await test(n)

if __name__=="__main__": asyncio.run(main())
