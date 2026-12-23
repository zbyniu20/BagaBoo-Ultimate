"""One private WSS room on loopback. Synthetic mono frames, no real microphone."""
import argparse
import math
import ssl
import subprocess
import tempfile
import zlib
from network import Station, serve, asyncio, pathlib, connect, json


async def run(path, seconds):
    cert, key = path/"localhost.crt", path/"localhost.key"
    subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "1",
                    "-subj", "/CN=localhost", "-addext", "subjectAltName=IP:127.0.0.1",
                    "-keyout", key, "-out", cert], check=True, capture_output=True)
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(cert, key)
    verify = ssl.create_default_context(cafile=str(cert))
    room = Station("123456")
    peers, tasks = [], []
    arrivals = [[] for _ in range(30)]
    heard = [0]*30
    payload = [0]*30
    last_seq = [0]*30
    now = asyncio.get_running_loop().time

    async def read(i, ws):
        async for packet in ws:
            payload[i] += len(packet) if isinstance(packet,bytes) else len(packet.encode())
            if isinstance(packet, bytes) and packet[:2] == b"V4":
                seq = int.from_bytes(packet[2:4], "little")
                assert seq == (last_seq[i]+1) % 65536, (i,seq,last_seq[i])
                last_seq[i] = seq
                count, extra = divmod(len(packet)-4, 484)
                assert 1 <= count <= 4 and not extra
                for offset in range(4, len(packet), 484):
                    assert int.from_bytes(packet[offset:offset+4], "little") != i+1
                heard[i] += count
            else:
                if isinstance(packet, bytes):
                    assert packet[:2] == b"Z4"
                    packet = zlib.decompress(packet[6:])
                frame = json.loads(packet)
                if frame[0] == "room":
                    assert frame[6] == 30
                    arrivals[i].append(now())

    async with serve(room.session, "127.0.0.1", 0, ssl=ctx, compression=None, max_size=1024) as listener:
        url = "wss://127.0.0.1:"+str(listener.sockets[0].getsockname()[1])
        try:
            for i in range(30):
                ws = await connect(url, ssl=verify, compression=None, proxy=None)
                peers.append(ws)
                await ws.send(json.dumps(["hello", 3, room.room]))
                assert json.loads(await ws.recv())[:2] == ["welcome", i+1]
                await ws.send('["stream",1]')
                assert json.loads(await ws.recv()) == ["stream", 1]
                await ws.send('["listen",true]')
                tasks.append(asyncio.create_task(read(i, ws)))
            tasks.append(asyncio.create_task(room.snapshots()))
            failures = []
            for speakers in (0, 4, 30):
                for a in arrivals:
                    a.clear()
                heard[:] = [0]*30
                payload[:] = [0]*30
                start = now()
                ticks = seconds*25
                for tick in range(ticks):
                    await asyncio.sleep(max(0, start+tick*.04-now()))
                    for i, ws in enumerate(peers):
                        if tick%3 == 0:
                            await ws.send(json.dumps(["pose",1,i*.1,0,0,0,1.58,0,-.3,1,0,.3,1,0,0,0]))
                        if i < speakers:
                            await ws.send(bytes([i+1])*480)
                await asyncio.sleep(.35)
                for t in tasks:
                    if t.done():
                        t.result()
                        raise RuntimeError("Premature disconnect")
                gaps = sorted(b-a for times in arrivals for a,b in zip(times,times[1:]))
                elapsed = now()-start
                hz = min(len(a) for a in arrivals)/elapsed
                p99 = gaps[math.ceil(.99*len(gaps))-1]
                p95 = gaps[math.ceil(.95*len(gaps))-1]
                expected = ticks*sum(min(4, speakers-int(i<speakers)) for i in range(30))
                print(f"{speakers} speakers, slowest {hz:.2f} Hz, pooled p95 {p95*1000:.1f} ms, frames {sum(heard)}/{expected}, "
                      f"p99 {p99*1000:.1f} ms, outgoing application data {8*sum(payload)/elapsed/1e6:.3f} Mbit/s", flush=True)
                if not (hz >= 9 and p95 <= .15 and .95*expected <= sum(heard) <= expected):
                    failures.append(speakers)
            assert not failures, failures
        finally:
            for t in tasks:
                t.cancel()
            await asyncio.gather(*tasks, return_exceptions=True)
            await asyncio.gather(*(w.close() for w in peers))
            room.store.db.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seconds", type=int, default=15, help="duration per speaker count")
    seconds = parser.parse_args().seconds
    if not 5 <= seconds <= 600:
        parser.error("Use a duration of 5 to 600 seconds")
    with tempfile.TemporaryDirectory() as tmp:
        asyncio.run(asyncio.wait_for(run(pathlib.Path(tmp), seconds), 3*seconds+45))
