"""Simulate server clock at a fixed 10Hz. All unlocks and trips use normal messages."""
import math, time
from unittest.mock import patch
from network import Station


def run(clock):
    station=Station("638211",True)
    guests=[station.admit(None) for _ in range(4)]
    def pose(p,x=0,z=0):
        clock.return_value+=.1
        station.handle(p,["pose",36,x,0,z,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0])
    def leg(p,x,z):
        x0,_,z0=p.position
        count=math.ceil(math.hypot(x-x0,z-z0)/.85)
        for i in range(1,count+1):
            pose(p,x0+(x-x0)*i/count,z0+(z-z0)*i/count)
        assert math.dist(p.position,[x,0,z])<.001,p.position
    def trip(p,x,z):
        leg(p,0,z)
        leg(p,x,z)
    def back(p):
        leg(p,0,p.position[2])
        leg(p,0,0)
    def drive(p,mode):
        return station.handle(p,["drive",mode])
    def ride(p,partner):
        return station.handle(p,["ride",partner.number if partner else 0])
    for i,g in enumerate(guests):
        pose(g)
        assert g.zone==-1 and drive(g,1) is None
        for door in range(7):
            seq=station.handle(g,["ask",door])[2]
            for j,c in enumerate(seq):
                clock.return_value+=.1
                assert station.handle(g,["digit",door,j,int(c)])==["step",door,j+1]
        pose(g)
        assert g.zone==36 and len(g.solved)==7
        assert drive(g,1 if i<2 else 2)[1] == (1 if i<2 else 2)
    a,b,c,d=guests
    assert len(station.codes)==28
    assert ride(a,b)==["seat",-2] and not b.riding
    assert ride(b,a)==["seat",a.number]
    leg(a,0,-8)
    pose(b)
    assert a.position==b.position
    assert ride(b,None)==["seat",0]
    back(a)
    back(b)
    trip(a,-12,-12)
    assert a.freight==1 and drive(a,2)==["busy"]
    trip(b,-12,-12)
    assert b.freight==0
    trip(c,-12,-12)
    trip(d,-12,-12)
    assert a.freight==c.freight==d.freight==1
    back(c)
    assert c.coins==90 and not d.coins and not a.coins
    back(a)
    assert station.banked==1 and not a.coins
    back(b)
    trip(b,12,-24)
    back(b)
    assert station.banked==3 and not b.coins
    while station.tide()>55: clock.return_value+=.1
    trip(a,0,-36)
    back(a)
    assert a.coins==b.coins==450 and a.contracts==b.contracts==1
    assert c.coins==90 and d.coins==0 and station.banked==0
    for _ in range(12): pose(a)
    assert a.coins==450
    station.leave(d)
    assert drive(a,2)[1]==2 and a.coins==450
    assert ride(a,b)[1]==-2
    assert ride(b,a)[1]==a.number
    station.leave(a)
    assert not b.riding
    print("Port OK • four guests • 28 private locks • ride, release, disconnect • shared 450 + 450 • independent 90 + 0 • no duplicate")

def pause(clock):
    station=Station("103907",True)
    p=station.admit(None)
    p.solved.add(6)
    def pose(dt,z):
        clock.return_value+=dt
        return station.handle(p,["pose",36,0,0,z,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0])
    pose(.1,0)
    station.handle(p,["drive",2])
    for step in range(1,11): pose(.1,-.9*step)
    pose(.6,-14.4)
    assert p.position[2]==-14.4,p.position
    pose(.1,-15.3)
    assert p.position[2]==-15.3
    pose(.1,-36)
    assert p.position[2]==-15.3 and not p.freight
    assert pose(2.5,-36)==["home"]
    assert p.position==[0,0,0] and not p.freight and not p.coins and not p.mileage
    pose(.1,-.5)
    assert p.position[2]==-.5
    station.store.db.close()
    print("Port sync OK • 600 ms gap • invalid jump • garage after lost sync • motion resumed")

if __name__=="__main__":
    with patch("station.time.monotonic",return_value=time.monotonic()+1.) as clock:
        run(clock)
        pause(clock)
