"""Synthetic records only. Uses neither production services nor real identities."""
from isolation import Station, Link, pose
from tempfile import TemporaryDirectory
from pathlib import Path
from unittest.mock import patch
import sqlite3, json, time, subprocess, sys

def perform(path):
    with patch("time.monotonic",return_value=time.monotonic()+1.) as clock:
        room=Station("142536",True,str(path))
        (a,ta),(b,tb),(c,tc),(d,td),(e,te)=[room.connect_profile(Link(),"") for _ in range(5)]
        def place(player):
            room.handle(player,["pose",2,*pose("")[2:-1]])
        for g in (a,b,c,d,e): place(g)
        assert not room.admin and room.handle(b,["role","BoyIsGamer"]) is None
        assert room.handle(b,["giant"])==["denied"]
        assert room.handle(b,["pair","BoyIsGamer"])==["role",""]
        for other in (b,c,d): assert room.handle(a,["invite_level",other.number,2])[0]=="offer_sent"
        assert room.handle(a,["invite_level",e.number,2])==["offer_error","busy"]
        assert len(room.invitations.pending)==3
        clock.return_value+=10
        place(a)
        assert room.handle(a,["invite_level",b.number,2])[0]=="offer_sent"
        assert len(room.invitations.pending)==1
        for sign in ("hi",-1,10,True,{},1.1):
            room.handle(c,["sign",sign])
            assert c.sign==-1
        for sign in range(10):
            clock.return_value+=3
            room.handle(c,["sign",sign])
            room.handle(c,["sign",9-sign])
            assert c.sign==sign
        assert room.handle(a,["report",b.number,"free text"])==["safety_error"]
        with patch.object(room.store,"file_report",side_effect=sqlite3.OperationalError):
            assert room.handle(a,["report",b.number,1])==["safety_error"]
        assert room.handle(a,["report",b.number,1])==["reported",b.number]
        assert room.handle(a,["report",b.number,1])==["safety_error"]
        assert room.handle(a,["block",b.number])[0]=="blocked"
        room.handle(a,["mute",b.number,False])
        assert b.number in a.silenced
        room.store.db.close()
        def moderate(*args):
            return subprocess.check_output([sys.executable,"server/moderate.py",str(path),*args],text=True).strip()
        record=moderate("--queue").split()
        assert len(record)==5 and record[2:]==[str(b.profile),"1","2"]
        assert moderate("--close",record[0])=="Closed 1" and moderate("--queue")==""
        room=Station("142536",True,str(path))
        b,_=room.connect_profile(Link(),tb)
        a,_=room.connect_profile(Link(),ta)
        for g,h in ((a,b),(b,a)):
            place(g)
            room.handle(g,["mute",h.number,False])
            assert room.handle(g,["invite_level",h.number,2])==["offer_error","unavailable"]
            snapshot=json.loads(room.view(g,room.snapshot()))
            assert h.number not in snapshot[14] and all(row[0]!=h.number for row in snapshot[7])
        room.store.file_report(a.profile,b.profile,2,2)
        with patch("time.time",return_value=time.time()+31*86400):
            room.store.expire()
        assert not room.store.db.execute("SELECT id FROM incidents").fetchall()
        room.store.file_report(a.profile,b.profile,0,-1)
        room.store.db.close()
        assert moderate("--erase",str(a.profile))=="Deleted profiles 1"
        room=Station("142536",True,str(path))
        assert not room.connect_profile(Link(),ta) and room.connect_profile(Link(),tb)
        assert not room.store.db.execute("SELECT id FROM incidents").fetchall()
        assert not room.store.blocked(b.profile)
        room.store.db.close()

with TemporaryDirectory() as tmp:
    perform(Path(tmp)/"test.db")
print("Local safety: 3 simultaneous, timeout, 10 signals, moderation error/receipt/close, bilateral block after restart, expiry and erasure OK")
