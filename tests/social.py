"""Simulate five arenas using the same poses, menus, snapshots and commands as clients."""
import time, json
from isolation import Station, Link
from playground import cell

def start(zone,count=2):
    s=Station("123456")
    peers=[s.admit(Link()) for i in range(count)]
    for p in peers:
        s.handle(p,["pose",zone,0,0,0,0,1.6,0,-.3,1,0,.3,1,0,0,0])
        assert p.zone==zone
    a=s.arenas[zone]
    now=time.monotonic()
    def tick(t):
        for p in peers: p.seen=t
        a.update(s.guests,t)
    tick(now)
    tick(now+5.1)
    if zone!=42: assert a.phase==2 and len(a.groups)==count
    return s,a,peers,tick,now+5.1

for count in [2,30]:
    s,a,peers,tick,t=start(39,count)
    leader=peers[0]
    assert not a.accept(leader,[.18,0,0],t+.1)
    tick(t+11)
    assert not a.tagged
    tick(t+12.1)
    assert len(a.tagged)==1
    assert a.phase==(3 if count==2 else 2)
    if count==30:
        tick(t+90.)
        assert a.winner==1
    s,a,peers,tick,t=start(40,count)
    for i in range(count-1): tick(t+6+i*1.2)
    assert a.winner==0 and set(a.groups.values())=={0}
    s,a,peers,tick,t=start(41,count)
    peers[0].position=[-9,0,-3]
    peers[1].position=[-9,0,-3]
    tick(t+.1)
    assert a.scores==[0.,0.]
    peers[1].position=[0,0,0]
    tick(t+.2)
    assert a.scores[0]>0
    tick(t+15.2)
    assert a.pad==1
    tick(t+90.)
    assert a.winner==0
    s,a,peers,tick,t=start(43,count)
    s.handle(peers[0],["arena"])
    assert a.ball[3]==0
    for goal in range(3):
        peers[0].position=[0,0,-7]
        a.action(peers[0],[],s.guests,t)
        for k in range(1,32): tick(t+k*.1)
        t+=3.1
    assert a.winner==0 and a.scores==[3.,0.]
s,a,peers,tick,t=start(42)
g,h=peers
idx=310
for p in [g,h]: s.handle(p,["arena",idx,0])
assert a.tiles=={idx:1} and a.rev==1
assert not a.clear(cell(idx)) and not a.accept(g,cell(idx),t+.02)
for rev in [1,2,3]: s.handle(h,["arena",idx,rev])
assert not a.tiles and a.rev==4
for bad in [-1,0,399,400,True,350]:
    s.handle(h,["arena",bad,4])
assert a.rev==4
s.handle(g,["arena",idx,4])
assert json.loads(s.view(h,s.snapshot()))[15][-1]=={str(idx):1}
s.leave(g)
assert a.tiles and s.arenas[42].tiles
s.leave(h)
assert not s.arenas[42].tiles
print("Social: 2/30, hide countdown, round timeout, chain infection, contest and rotation, goals, edit race, room cleanup passed")

for count in [2,30]:
    for zone in (44,45):
        s,a,peers,tick,t=start(zone,count)
        for i in range(1,270):
            if a.phase==3: break
            peers[0].position=[a.ball[0],0,a.ball[1]]
            tick(t+i*.15)
        assert a.phase==3 and a.winner==0 and a.scores[1]==0
print("Beacon and star relay • 2 and 30 synthetic poses OK")
