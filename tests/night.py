"""Normal server inputs for the three new jobs. The clock stands in for transport delays."""
import math, time
from unittest.mock import patch
from network import Station
import harbor

def test(clock):
    room=Station("291115",True)
    a,b,c,d=[room.connect_profile(None,"")[0] for _ in range(4)]
    def pose(p,x,z):
        clock.return_value+=.1
        room.handle(p,["pose",36,x,0,z,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0])
        assert math.dist(p.position,[x,0,z])<.001,p.position
    def move(p,x,z):
        x0,_,z0=p.position
        count=math.ceil(math.hypot(x0-x,z0-z)/.82)
        for i in range(1,count+1):
            pose(p,x0+(x-x0)*i/count,z0+(z-z0)*i/count)
    def trip(p,x,z):
        move(p,0,z)
        move(p,x,z)
    def back(p):
        move(p,0,p.position[2])
        move(p,0,0)
    def job(p,i):
        r=room.handle(p,["mission",i])
        assert r[13]==i
    for p in (a,b,c,d):
        p.solved.add(6)
        pose(p,0,0)
        room.handle(p,["drive",1 if p in (a,b) else 2])
    job(a,4)
    job(b,4)
    job(c,5)
    assert room.account(c)[20]==c.real
    assert room.snapshot()[7][2][15]==c.real
    trip(a,-24,-24)
    trip(b,24,-24)
    assert room.account(b)[14]==5
    back(a)
    trip(a,0,-48)
    back(a)
    back(b)
    assert a.coins==b.coins==450 and a.job==b.job==0
    assert not room.storm.members
    trip(c,*harbor.POINTS[5][c.real])
    assert c.seals==7 and not c.heat
    back(c)
    assert c.coins==520 and c.latest_delivery==12
    job(c,5)
    trip(c,*harbor.POINTS[5][(c.real+1)%3])
    assert c.heat==5 and not c.seals
    assert room.handle(c,["rescue"])==["home"]
    assert c.coins==520 and not c.job
    job(a,6)
    assert not room.account(a)[23]
    job(b,6)
    job(c,6)
    job(d,6)
    assert room.account(c)[21:24]==[0,[0,0],True]
    assert room.account(d)[21]==1
    assert room.handle(a,["ride",b.number])==["seat",-1]
    room.water_start=clock.return_value
    trip(b,0,-12)
    back(b)
    for p in (a,c):
        move(p,12,0)
        move(p,12,-36)
        back(p)
    assert room.convoy.teams=={} and a.last_score==[0,6,1]
    assert a.coins==1150 and c.coins==1220 and b.coins==450 and d.coins==0
    before=room.account(a)[5]
    for i in range(12):
        room.snapshot()
        pose(a,0,0)
    assert a.coins==before
    job(d,6)
    clock.return_value+=48
    room.snapshot()
    assert d.job==0 and not d.coins
    job(a,6)
    job(b,6)
    room.leave(a)
    clock.return_value+=92
    room.snapshot()
    assert not room.convoy.teams and not b.job
    job(b,4)
    clock.return_value+=92
    pose(b,0,0)
    assert not b.job and b.coins==450
    room.store.db.close()
    print("Black tide split 450/450, decoy, rescue, 4 players, 6:1, timeout and disconnect OK")

if __name__=="__main__":
    with patch("station.time.monotonic",return_value=time.monotonic()+1.) as clock:
        test(clock)
