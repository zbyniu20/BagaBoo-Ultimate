"""Private 30-speaker mix, compatibility, bounded delivery and zone changes."""
from isolation import Station, Link, pose
import asyncio, time, zlib, struct

async def run():
    s=Station("123456")
    peers=[s.admit(Link()) for i in range(30)]
    for i,p in enumerate(peers):
        s.handle(p,pose("1000016"))
        s.handle(p,["listen",True])
        p.position=[i*.2,0,0]
        assert s.handle(p,["stream",1])==["stream",1]
    raw=s.view(peers[0],s.snapshot())
    blob=s.compact_frame(raw)
    assert blob[:2]==b"Z4" and zlib.decompress(blob[6:])==raw.encode()
    assert struct.unpack_from("<I",blob,2)[0]==len(raw.encode())
    print("JSON",len(raw.encode()),"compressed",len(blob))
    a,b,c,d,e,f=peers[:6]
    for p in peers: await s.voice(p,bytes([p.number])*480)
    b.quiet=True
    c.route="1000017"
    d.gagged=True
    e.silenced.add(a.number)
    f.link.stall=True
    await s.flush_audio()
    data=a.link.messages[0]
    assert data[:4]==b"V4\1\0" and len(data)==1940
    assert [data[i] for i in range(4,len(data),484)]==[6,7,8,9]
    assert not any(p.link.messages for p in [b,c,f])
    assert not any(p.buffered for p in peers)
    for p in peers:
        p.link.stall=False
        p.quiet=p.gagged=False
        p.route=a.route
        p.sent=0
        p.silenced.clear()
    b.compact=False
    await s.voice(a,bytes(480))
    await s.flush_audio()
    assert len(b.link.messages[-1])==484
    # Four frames arriving at once must stay bounded and ordered.
    a.sent=0
    for i in [31,32,33,34]: await s.voice(a,bytes([i])*480)
    assert len(a.buffered)==3
    await s.flush_audio()
    assert [raw[4] for raw in b.link.messages[-3:]]==[31,32,33]
    a.sent=0
    await s.voice(a,bytes(480))
    s.handle(a,["quiet",True])
    s.handle(a,["quiet",False])
    assert not a.buffered
    a.sent=0
    await s.voice(a,bytes(480))
    s.handle(a,pose("1000017"))
    assert not a.buffered
    print("30 speakers • four nearest, mute, quiet, routes, gag, slow socket and legacy receiver passed")

if __name__=="__main__": asyncio.run(run())
