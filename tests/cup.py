from network import Station
from unittest.mock import patch
import time

def run(clock):
    s=Station("163398",True)
    users=[s.admit(None) for _ in range(30)]
    for game in range(16):
        for g in users:
            result=s.handle(g,["cup",game])
            assert result[0]=="registered"
        rid,kind,seed,left,group,results,_=s.snapshot()[11]
        assert len(group)==30 and left==6 and kind==game and not results
        assert s.handle(users[0],["cup",rid,1,1]) is None
        clock.return_value+=11
        target={0:4,1:5,7:12,14:5,15:5}.get(game,6)
        for g in users:
            assert s.handle(g,["cup",rid,target,1])==["ranked"]
            assert s.handle(g,["cup",rid,target,1]) is None
        assert len(s.snapshot()[11][5])==30
        clock.return_value+=9
        assert not s.snapshot()[11]
    print("16 races, 30 entries each, countdown, forged early finish, duplicate results and expiry OK")

if __name__=="__main__":
    with patch("station.time.monotonic",return_value=time.monotonic()+1.) as clock:
        run(clock)
