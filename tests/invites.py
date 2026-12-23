"""Invitation timing is measured on the server. No wall-clock sleeps here."""
from isolation import Station, Link, pose
from unittest.mock import patch
import json

def test(clock):
    s=Station("142532",True)
    (a,ta),(b,tb),(c,tc)=[s.connect_profile(Link(),"") for i in range(3)]
    def place(g,zone=2):
        s.handle(g,["pose",zone,*pose("")[2:-1]])
    def send(g,b):
        place(g)
        return s.handle(g,["invite_level",b.number,2])
    def reply(g,num,v):
        return s.handle(g,["answer_level",num,v])
    def view(g):
        return json.loads(s.view(g,s.snapshot()))[13]
    assert send(a,a)==["offer_error","unavailable"]
    assert send(a,b)==["offer_sent",b.number,1]
    assert view(b)[0]==[1,a.number,2,10000,1] and view(c)==[[],[]]
    assert send(a,b)==send(c,b)==send(a,c)==["offer_error","busy"]
    assert reply(c,1,True)==["offer_error","expired"]
    assert reply(b,1,1) is None
    clock.return_value+=9.999
    assert view(b)[0][3]==1
    clock.return_value=base+10.
    assert reply(b,1,True)==["offer_error","expired"]
    assert view(a)[1][1]=="timeout" and not view(b)[0]
    assert send(a,b)[2]==2
    assert reply(b,1,False)==["offer_error","expired"] and view(b)[0][0]==2
    assert reply(b,2,False)==["declined",2] and view(a)[1][1]=="declined"
    s.leave(a)
    a,_=s.connect_profile(Link(),ta)
    assert send(a,b)[2]==3
    clock.return_value+=10
    assert send(a,b)==["offer_error","limit"]
    assert send(a,c)[2]==1
    assert reply(c,4,True)==["join_level",4,2,""]
    assert reply(c,4,True)==["offer_error","expired"]
    assert send(a,c)[2]==1
    place(a,4)
    assert reply(c,5,True)==["offer_error","expired"]
    a.solved.add(6)
    place(a,36)
    assert s.handle(a,["invite_level",c.number,36])==["offer_error","locked"]
    c.solved.add(6)
    assert s.handle(a,["invite_level",c.number,36])[0]=="offer_sent"
    assert reply(c,6,True)[2]==36
    s.handle(a,pose("1000016"))
    assert s.handle(a,["invite_level",c.number,37])[0]=="offer_sent"
    assert "1000016" not in s.view(c,s.snapshot())
    assert reply(c,7,True)[3]=="1000016"
    assert send(c,b)[0]=="offer_sent"
    s.handle(b,["mute",c.number,True])
    assert not view(b)[0] and send(c,b)[1]=="unavailable"
    assert send(b,a)[0]=="offer_sent"
    s.leave(b)
    assert not view(a)[0]
    print("Invitations: 9.999/10 s, timeout, decline, 3 attempts, reconnect, acceptance, replay, locked, postcard, mute and leave OK")

import time
base=time.monotonic()+1
with patch("station.time.monotonic",return_value=base) as clock:
    test(clock)
