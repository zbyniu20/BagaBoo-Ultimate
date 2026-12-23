"""A quiet player cannot send or receive audio, invitations or car rides."""
import asyncio
from isolation import Station, Link, pose

async def run():
    server = Station("123456", True)
    a, b = [server.admit(Link()) for i in range(2)]
    for p in (a, b):
        server.handle(p, ["pose", 1, *pose("")[2:-1]])
        server.handle(p, ["listen", True])
    assert server.handle(a, ["invite_level", b.number, 1])[0] == "offer_sent"
    server.handle(b, ["quiet", True])
    assert not server.invitations.pending
    server.handle(b, ["listen", True])
    assert not b.listening
    for src, dst in [(a,b), (b,a)]:
        assert server.handle(src, ["invite_level", dst.number, 1]) == ["offer_error", "unavailable"]
        await server.voice(src, bytes(480))
        assert not dst.link.messages
    a.zone = b.zone = 36
    assert server.handle(a, ["ride", b.number]) == ["seat", -1]
    server.handle(b, ["quiet", False])
    assert not b.listening
    assert server.handle(a, ["ride", b.number]) == ["seat", -2]
    server.mute(b, a, True)
    assert a.invite == 0
    assert server.handle(a, ["ride", b.number]) == ["seat", -1]
    print("Quiet mode, ride cancellation and bilateral mute OK")

if __name__ == "__main__":
    asyncio.run(run())
