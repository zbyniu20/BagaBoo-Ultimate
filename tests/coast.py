"""Simulate genuine movements to the outer edge, no skipped trips."""
from unittest.mock import patch
import math
from network import Station
import harbor

with patch("time.monotonic",return_value=100.) as clock:
    server=Station("128905",True)
    p=server.admit(None)
    p.last=clock.return_value
    p.solved.add(6)
    def pose(x,z):
        clock.return_value+=.1
        server.handle(p,["pose",36,x,0,z,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0])
    def leg(x,z):
        ox,_,oz=p.position
        count=math.ceil(math.hypot(x-ox,z-oz)/.8)
        for t in range(1,count+1): pose(ox+(x-ox)*t/count,oz+(z-oz)*t/count)
        assert math.dist((x,z),(p.position[0],p.position[2]))<.01,(x,z,p.position)
    pose(0,0)
    server.handle(p,["drive",2])
    pose(0,-432)
    assert p.position==[0,0,0]
    leg(348,0)
    leg(348,-420)
    leg(-348,-420)
    leg(-348,36)
    leg(0,36)
    leg(0,0)
    for x,z in harbor.SIGNALS:
        assert not harbor.accessible(x,z,False) and harbor.accessible(x,z,True)
        assert all(harbor.accessible(x,z+i/10,True) for i in range(61))
        assert not harbor.accessible(x+1.6,z+2,True)
    assert not harbor.accessible(360.1,0,True) and not harbor.accessible(0,-433,False)
    assert not harbor.basin(60,-36) and harbor.basin(0,-36)
    server.store.db.close()
print("Coast server: perimeter, 9 interiors, garage, teleport and bounds OK")
for x,z in harbor.HOUSES[9:]:
    assert not harbor.accessible(x,z,False)
    assert all(harbor.accessible(x,z+i/10,True) for i in range(61))
assert len(harbor.PRICE)==len(harbor.LIMIT)==8
print("9 additional exhibits accessible to pedestrians and 8 garage models OK")
