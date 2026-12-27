"""Opt-in public signalling test. The loopback adapter supports HTTPS_PROXY clients."""
import asyncio, json, sys, websockets, re
from urllib.parse import parse_qs,urlsplit
async def forward(source,target,direction):
    async for msg in source:
        event=json.loads(msg)
        print(direction,event.get("type","?"),flush=True)
        await target.send(msg)
async def bridge(client):
    path=client.request.path
    parsed=urlsplit(path)
    name=parse_qs(parsed.query).get("id",[""])[0]
    if parsed.path!="/peerjs" or not re.fullmatch(r"bbu82-(?:guest-[0-9a-f]{24}|[0-9]{8})",name):return
    try:
        async with websockets.connect("wss://0.peerjs.com"+path,open_timeout=9,close_timeout=2,max_size=65536) as remote:
            tasks=[asyncio.create_task(forward(client,remote,"tx")),asyncio.create_task(forward(remote,client,"rx"))]
            done,pending=await asyncio.wait(tasks,return_when=asyncio.FIRST_COMPLETED)
            for task in pending:task.cancel()
            await asyncio.gather(*tasks,return_exceptions=True)
    except Exception as e: print(type(e).__name__,flush=True)
async def run():
    async with websockets.serve(bridge,"127.0.0.1",int(sys.argv[1]),max_size=65536):
        await asyncio.Future()
asyncio.run(run())
