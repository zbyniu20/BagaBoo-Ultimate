"""Drive a crew through Fog Vault using ordinary poses at 10 Hz."""
from network import Station
from unittest.mock import patch
from pathlib import Path
import tempfile, math
from harbor import POINTS

def run(clock,path):
    import time
    clock.return_value=time.perf_counter()+200.
    s=Station("938273",True,path)
    a,token=s.connect_profile(None,"")
    b,_=s.connect_profile(None,"")
    c,_=s.connect_profile(None,"")
    def act(p,*msg): return s.handle(p,list(msg))
    def pose(p,x,z):
        clock.return_value+=.1
        act(p,"pose",36,x,0,z,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0)
        assert math.dist((x,0,z),p.position)<.01,(x,z,p.position)
    def leg(p,x,z):
        x0,_,z0=p.position
        count=math.ceil(math.dist((x0,z0),(x,z))/.82)
        for i in range(1,count+1):
            pose(p,x0+(x-x0)*i/count,z0+(z-z0)*i/count)
    def wait(p,n):
        for i in range(n): pose(p,p.position[0],p.position[2])
    for p in (a,b,c):
        p.solved.add(6)
        pose(p,0,0)
        act(p,"drive",1)
        assert act(p,"mission",7)[13]==7
        assert act(p,"mission",8)==["busy"]
    assert act(b,"ride",a.number)==["seat",-1]
    leg(b,48,0)
    leg(b,48,-24)
    wait(b,13)
    assert not s.vault.mask
    leg(a,-48,0)
    leg(a,-48,-24)
    wait(a,6)
    assert not s.vault.mask and s.account(a)[25]>.4
    leg(a,-48,-21)
    assert not a.hold
    leg(a,-48,-24)
    wait(a,11)
    assert s.vault.mask==1
    leg(c,0,-84)
    wait(c,18)
    assert s.vault.mask==3 and a.heat and b.heat and c.heat
    wait(b,13)
    assert s.vault.mask==7 and not any(g.heat for g in (a,b,c))
    leg(b,48,0)
    leg(b,0,0)
    wait(b,10)
    assert all(g.coins==600 and g.missions==64 and g.wins==1 for g in (a,b,c))
    s.leave(a)
    a,_=s.connect_profile(None,token)
    assert a.coins==600 and a.missions==64
    act(b,"mission",7)
    s.vault.deadline=clock.return_value-1.
    wait(b,1)
    assert b.job==0 and b.coins==600 and b.loss==1
    s.store.db.close()
    print("Vault: order, hold reset, three contributors, chase, payout once, reload and timeout OK")

with tempfile.TemporaryDirectory() as d, patch("time.monotonic") as clock:
    run(clock,Path(d)/"profiles.sqlite3")
