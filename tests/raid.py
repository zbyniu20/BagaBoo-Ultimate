# Integration via the server's ordinary messages and a synthetic 10 Hz clock.
from network import Station
from unittest.mock import patch
import time, math
from tempfile import TemporaryDirectory
from pathlib import Path


def run(clock,db):
    s=Station("938273",True,db)
    a,token=s.connect_profile(None,"")
    b,_=s.connect_profile(None,"")
    c,_=s.connect_profile(None,"")
    def msg(g,*p): return s.handle(g,list(p))
    def pose(g,x,z):
        clock.return_value+=.1
        msg(g,"pose",36,x,0,z,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0)
        assert math.dist((x,0,z),g.position)<.01,(x,z,g.position)
    def leg(g,x,z):
        x0,_,z0=g.position
        count=math.ceil(math.dist((x0,z0),(x,z))/.84)
        for i in range(1,count+1):
            pose(g,x0+(x-x0)*i/count,z0+(z-z0)*i/count)
    for g in [a,b,c]:
        g.solved.add(6)
        pose(g,0,0)
        msg(g,"drive",1 if g!=c else 2)
        assert msg(g,"tune",0)==["funds"]
        assert msg(g,"vehicle",1)==["funds"]
        assert msg(g,"vehicle",-1)==["busy"]
        assert msg(g,"park")[11]
        assert not msg(g,"park")[11]
    msg(c,"mission",1)
    leg(c,-24,0)
    leg(c,-24,-12)
    assert c.seals==1 and not c.heat
    leg(c,0,-12)
    leg(c,0,0)
    assert c.coins==190
    assert msg(c,"vehicle",1)[5]==10
    assert msg(c,"vehicle",1)[5]==10
    msg(a,"mission",3)
    msg(b,"mission",3)
    leg(a,-24,0)
    leg(a,-24,-36)
    assert a.heat and s.raid.mask==1
    leg(b,24,0)
    leg(b,24,-48)
    assert s.raid.mask==3
    leg(b,0,-48)
    leg(b,0,-60)
    assert s.raid.mask==7
    leg(b,0,0)
    assert a.coins==b.coins==600 and c.coins==10 and a.wins==b.wins==1
    assert not a.job and not b.job and not s.raid.mask
    for _ in range(10): pose(b,0,0)
    assert b.coins==600
    leg(a,-24,0)
    leg(a,0,0)
    assert msg(a,"tune",1)[5]==420
    assert msg(a,"tune",1)[5]==420
    assert msg(a,"vehicle",2)[5]==110
    s.leave(a)
    a,_=s.connect_profile(None,token)
    assert a.vehicle==2 and a.coins==110 and a.tuning==2 and a.wins==1
    msg(c,"mission",2)
    leg(c,24,0)
    leg(c,24,-24)
    assert c.heat
    for _ in range(65): pose(c,24,-24)
    assert not c.job and not c.heat and c.loss==1 and c.coins==10
    assert msg(c,"rescue")==["home"]
    s.store.db.close()
    print("Port: three players, courier, split 600/600, shop, reload, chase and capture OK")


if __name__=="__main__":
    with TemporaryDirectory() as root, patch("station.time.monotonic",return_value=time.monotonic()+1.) as clock:
        run(clock,Path(root)/"game.sqlite3")
