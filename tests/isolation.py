"""Private maps, listener preferences and slow peers on an isolated local station."""
import asyncio
import json
from pathlib import Path
import sys
import tempfile
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"server"))
from station import Station

class Link:
    def __init__(self,stall=False):
        self.transport=self
        self.stall=stall
        self.messages=[]

    def get_write_buffer_size(self): return 0

    async def send(self,data):
        if self.stall: await asyncio.sleep(.2)
        self.messages.append(data)

def pose(code):
    return ["pose",37,0,0,0,0,1.6,0,-.3,1,0,.3,1,0,0,0,code]

async def verify(database):
    s=Station("123456",True,database)
    (a,ta),(b,tb),(c,_),(d,_)= [s.connect_profile(Link(),"") for i in range(4)]
    for p,r in [(a,"1000016"),(b,"1000016"),(c,"1000123")]:
        s.handle(p,pose(r))
        s.handle(p,["listen",True])
    s.handle(d,["pose",1,*pose("")[2:-1]])
    s.handle(d,["listen",True])
    view=lambda who: json.loads(s.view(who,s.snapshot()))
    assert [row[0] for row in view(a)[7]]==[a.number,b.number]
    assert [row[0] for row in view(d)[7]]==[d.number]
    assert "1000016" not in s.view(a,s.snapshot())
    for bad in [None,True,0.0,[],{},"text","", "1"*20]:
        s.handle(c,pose(bad))
        assert c.route=="1000123"
    await s.voice(a,bytes(480))
    assert len(b.link.messages)==1 and not c.link.messages and not d.link.messages
    s.handle(b,["report",a.number])
    assert view(b)[12]==[a.number] and view(a)[12]==[]
    for p in (a,b,c,d): s.leave(p)
    s.store.db.close()
    s=Station("654321",True,database)
    s.admit(Link())
    b,_=s.connect_profile(Link(),tb)
    a,_=s.connect_profile(Link(),ta)
    for p in (a,b): s.handle(p,pose("1000016"))
    s.handle(b,["listen",True])
    await s.voice(a,bytes(480))
    assert view(b)[12]==[a.number] and not b.link.messages
    s.handle(b,["mute",a.number,False])
    a.sent=0
    await s.voice(a,bytes(480))
    assert len(b.link.messages)==1 and not s.store.mutes(b.profile)
    s.leave(a)
    a,_=s.connect_profile(Link(),ta)
    assert a.number not in b.silenced
    a.link.stall=True
    task=asyncio.create_task(s.deliver(a,"late"))
    await s.deliver(b,"ready")
    assert b.link.messages[-1]=="ready" and not task.done()
    await task
    assert not a.link.messages
    s.store.db.close()
    print("Map and audio isolation, persistent mute, unmute, slow receiver OK")

if __name__=="__main__":
    with tempfile.TemporaryDirectory() as folder:
        asyncio.run(verify(str(Path(folder)/"profiles.db")))
