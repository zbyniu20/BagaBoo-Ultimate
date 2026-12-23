import json
from network import Station
from blackout import Blackout, PADS, floor

s=Station("981273",True)
b=s.blackout
p=[s.admit(None) for _ in range(30)]
def at(g,x,z):
    g.zone=38
    g.position=[x,0,z]
    g.pose=[0,1.6,0,-.3,1,0,.3,1,0,0]
def tick(t):
    for g in p: g.seen=t
    b.update(s.guests,t)
for i,g in enumerate(p): at(g,i%9,0)
assert not floor(-5,-3) and floor(0,0)
assert not b.accept(p[0],[10,0,-15],.1)
tick(1)
assert b.phase==1
tick(8)
assert b.hunter==p[0].number and len(b.players)==30
at(p[1],0,0)
tick(10)
assert not b.caught
tick(13)
assert b.caught=={p[1].number}
assert not b.accept(p[1],[.3,0,0],13.1)
at(p[2],.2,0)
at(p[0],-8,0)
tick(13.2)
assert not b.caught
for i,(x,z) in enumerate(PADS):
    at(p[2],x,z)
    for k in range(8): tick(14+i+.1*k)
    assert b.step==i+1
assert b.winner==2
tick(24)
tick(25)
tick(33)
assert b.hunter==p[1].number
tick(124)
assert b.winner==1
tick(132)
tick(133)
tick(141)
s.leave(p[2])
tick(142)
assert b.phase==0
for g in p[3:]: g.zone=-1
at(p[0],0,0)
at(p[1],0,0)
tick(150)
tick(158)
tick(164)
assert b.winner==1
assert len(json.loads(s.view(p[0],s.snapshot())))==16
assert len(json.loads(s.view(p[3],s.snapshot())))==15
s.store.db.close()
print("Blackout 2/30, cooldown, rescue, relay chain, timeout, spectator isolation, rotation and leave OK")
