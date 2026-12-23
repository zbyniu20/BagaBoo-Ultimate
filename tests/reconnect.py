"""Loopback with application delay, skipped updates and reconnect. Temporary profiles."""
from network import Station, serve, asyncio, connect, json
from tempfile import TemporaryDirectory
from pathlib import Path
import time
from unittest.mock import patch


async def test(db):
    station=Station("951333", True, db)
    async with serve(station.session,"127.0.0.1",0) as listener:
        url="ws://127.0.0.1:"+str(listener.sockets[0].getsockname()[1])
        async def message(ws,*args):
            await ws.send(json.dumps(args))
            return json.loads(await asyncio.wait_for(ws.recv(),1))
        async with connect(url) as first,connect(url) as second:
            a=await message(first,"hello",3,station.room,"")
            b=await message(second,"hello",3,station.room,"")
            assert a[3] and a[3]!=b[3] and not a[6]
            assert station.connect_profile(None,a[3]) is None
            pin=station.issue()
            assert await message(first,"pair",pin)==["role","BoyIsGamer"]
            assert await message(second,"pair",pin)==["role",""]
            code=(await message(first,"ask",6))[2]
            for i,c in enumerate(code):
                await asyncio.sleep(.035+.025*i)
                assert await message(first,"digit",6,i,int(c))==["step",6,i+1]
            assert await message(second,"report",a[1])==["reported",a[1]]
            assert (await message(first,"review"))[1]==[[a[1],1,False]]
            assert await message(first,"gag",b[1])==["moderated",b[1],True]
            assert await message(first,"gag",b[1])==["moderated",b[1],False]
            for ws in [first,second]:
                await ws.send(json.dumps(["pose",1,0,0,0,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0]))
            await first.send(json.dumps(["sound"]))
            await asyncio.sleep(.15)
            room=station.snapshot()
            assert room[9]["1"][3]==a[1]
            assert all(v not in json.dumps(room) for v in [pin,a[3],b[3],code])
            assert await message(first,"relay")==["lit",1]
            assert station.snapshot()[10]==[1]
            assert await message(second,"echo")==["lure",1]
            assert not station.snapshot()[9]
            station.guests[a[1]].coins=345
            await first.close()
            await asyncio.sleep(.08)
            async with connect(url) as again:
                response=await message(again,"hello",3,station.room,a[3])
                assert response[3:]==["",a[4],[6],True] and station.guests[response[1]].coins==345
    station.store.db.close()
    reboot=Station("456789", True,db)
    stranger,_=reboot.connect_profile(None,b[3])
    assert not reboot.register(stranger,reboot.issue())
    admin,issued=reboot.connect_profile(None,a[3])
    assert reboot.admin is admin and admin.coins==345 and not issued and not admin.solved
    assert not reboot.connect_profile(None,"f"*64)
    now=time.monotonic()
    with patch("station.time.monotonic",return_value=now) as clock:
        for i in range(120):
            clock.return_value+=.1
            if i%4==0: continue
            reboot.handle(admin,["pose",8,i*.21,0,0,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0])
        assert abs(admin.position[0]-119*.21)<.01
        before=admin.position[:]
        reboot.handle(admin,["pose",8,72,0,0,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0])
        assert admin.position==before
    reboot.store.db.close()
    print("Profiles, resume, single owner, delay 35..160ms, 25% skipped poses, teleport, moderation and shared threat OK")

if __name__=="__main__":
    with TemporaryDirectory() as tmp:
        asyncio.run(test(Path(tmp)/"test.sqlite3"))
