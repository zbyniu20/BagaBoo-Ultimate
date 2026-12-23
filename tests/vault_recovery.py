"""Last contributor drops while a second driver is waiting for the alarm."""
import time
from unittest.mock import patch
from network import Station
from harbor import POINTS

with patch("station.time.monotonic",return_value=time.monotonic()+1.) as clock:
    s=Station("738623")
    a,b,c=[s.admit(None) for _ in range(3)]
    def pose(p):
        clock.return_value+=.1
        s.handle(p,["pose",36,*p.position,0,1.6,0,-.4,1,-.3,.4,1,-.3,0,0])
    for g in (a,b,c):
        g.solved.add(6)
        pose(g)
        s.handle(g,["drive",1])
        s.handle(g,["mission",7])
    s.vault.mask=7
    s.vault.members={a.number}
    pose(b)
    assert b.coins==0 and b.job==7
    s.leave(a)
    assert s.vault.mask==3 and not s.vault.members
    x,z=POINTS[7][2]
    b.position=[x,0,z]
    for _ in range(13): pose(b)
    assert s.vault.members=={b.number}
    pose(c)
    assert c.coins==0 and c.job==7
    b.position=[0,0,0]
    for _ in range(6): pose(b)
    assert b.coins==1800 and c.coins==0 and not s.vault.mask
    assert b.wins==1 and b.job==c.job==0
    s.store.db.close()
    print("Vault: non-contributor cannot redeem, dropped courier, repeat alarm, payout once OK")
