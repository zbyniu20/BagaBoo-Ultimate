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
    assert send(a,b)==send(c,b)==["offer_error","busy"]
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
    assert send(a,b)==["offer_sent",b.number,1]
    assert reply(b,4,False)==["declined",4]
    assert send(a,c)[2]==1
    assert reply(c,5,True)==["join_level",5,2,""]
    assert reply(c,4,True)==["offer_error","expired"]
    assert send(a,c)[2]==1
    place(a,4)
    assert reply(c,6,True)==["offer_error","expired"]
    a.solved.add(6)
    place(a,36)
    assert s.handle(a,["invite_level",c.number,36])==["offer_error","locked"]
    c.solved.add(6)
    assert s.handle(a,["invite_level",c.number,36])[0]=="offer_sent"
    assert reply(c,7,True)[2]==36
    s.handle(a,pose("1000016"))
    assert s.handle(a,["invite_level",c.number,37])[0]=="offer_sent"
    assert "1000016" not in s.view(c,s.snapshot())
    assert reply(c,8,True)[3]=="1000016"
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

def simultaneous():
    s=Station("921734",True)
    peers=[s.admit(Link()) for i in range(30)]
    for g in peers:
        s.handle(g,["pose",1,*pose("")[2:-1]])
    # 29 senders choose the same recipient. Only one can occupy that inbox.
    for i,src in enumerate(peers[1:]):
        result=s.handle(src,["invite_level",1,1])
        assert result[0]=="offer_sent" if i==0 else result==["offer_error","busy"]
    assert s.handle(peers[0],["answer_level",1,False])==["declined",1]
    # All 30 act as both sender and recipient, with private counters.
    for i,src in enumerate(peers):
        dst=peers[(i+1)%30]
        assert s.handle(src,["invite_level",dst.number,1])==["offer_sent",dst.number,1]
    snapshot=s.snapshot()
    for i,dst in enumerate(peers):
        incoming,outgoing=json.loads(s.view(dst,snapshot))[13]
        assert incoming[1]==peers[i-1].number and outgoing[2]==peers[(i+1)%30].number
        assert incoming[0]!=outgoing[0]
    for i,dst in enumerate(peers):
        incoming,_=s.invitations.private(dst,time.monotonic())
        assert s.handle(dst,["answer_level",incoming[0],True])==["join_level",incoming[0],1,""]
    assert not s.invitations.pending
    print("30 private inboxes, one winner for 29 simultaneous requests, 30 accepted OK")
simultaneous()

def budgets():
    for size in (2,4,8,16,30):
        s=Station("921734",True)
        peers=[s.admit(Link()) for i in range(size)]
        src=peers[0]
        with patch("station.time.monotonic",return_value=base) as clock:
            for cycle in range(5):
                clock.return_value=base+cycle*10
                s.handle(src,["pose",1,*pose("")[2:-1]])
                for i,dst in enumerate(peers[1:]):
                    reply=s.handle(src,["invite_level",dst.number,1])
                    assert reply[0]=="offer_sent" if i<3 else reply==["offer_error","busy"]
                assert len(s.invitations.pending)==min(3,size-1)
            s.handle(peers[1],["mute",src.number,True])
            s.invitations.expire(s.guests,clock.return_value)
            assert peers[1].number not in s.invitations.pending
    print("2/4/8/16/30, five timeouts, three open slots, block OK")
budgets()
