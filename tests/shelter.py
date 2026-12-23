"""Role-specific views, grace period, voice and slow sockets in one live room."""
from isolation import Station, Link, pose
import asyncio, json, time

async def run():
    s=Station("450908")
    a,b,c,d,e=[s.admit(Link()) for i in range(5)]
    def walk(g,x):
        s.handle(g,["pose",39,x,*pose("")[3:-1]])
    for g in (a,b,c,d,e):
        walk(g,0.)
        s.handle(g,["listen",True])
        s.handle(g,["stream",1])
    d.zone=1
    e.link.stall=True
    h=s.arenas[39]
    h.phase=2
    h.groups={1:0,2:1,3:1,5:1}
    h.until=h.release=time.monotonic()+10
    for _ in range(8): walk(a,.02)
    assert a.position[0]==0
    task=asyncio.create_task(s.snapshots())
    try:
        await asyncio.sleep(.36)
        def ids(g):
            return [r[0] for r in json.loads(g.link.messages[-1])[7] if r[1]==39]
        for g in [a,b,c,d]: g.compact=False
        await asyncio.sleep(.25)
        assert ids(a)==[1] and ids(b)==[1,2,3,5] and ids(d)==[]
        assert not e.link.messages and len(a.link.messages)>=3
        for compressed in [False,True]:
            b.compact=compressed
            b.sent=0
            await s.voice(b,bytes(480))
            await s.flush_audio()
            assert not any(isinstance(v,bytes) and len(v)==484 for v in a.link.messages)
            assert any(isinstance(v,bytes) and len(v)==484 for v in c.link.messages)
        h.release=time.monotonic()-1
        await asyncio.sleep(.18)
        assert 2 in ids(a)
        start=len(a.link.messages)
        b.sent=0
        await s.voice(b,bytes(480))
        await s.flush_audio()
        # A concurrent snapshot can arrive immediately after the audio packet.
        expected=b.number.to_bytes(4,"little")+bytes(480)
        assert [v for v in a.link.messages[start:] if isinstance(v,bytes)]==[expected]
    finally:
        task.cancel()
        await asyncio.gather(task,return_exceptions=True)
    a.zone=38
    s.blackout.caught.add(a.number)
    for _ in range(8):
        s.handle(a,["pose",38,.02,*pose("")[3:-1]])
    assert a.position[0]==0.
    for p in (a,b,c,d,e): s.leave(p)
    assert not s.blackout.caught
    print("Hide: frozen, masked positions, mute both formats, release, stalled socket OK")

asyncio.run(run())
