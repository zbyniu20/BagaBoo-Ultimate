"""Private persistent board: explicit slots, restart, conflict and rollback."""
from network import Station
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
import sqlite3

with TemporaryDirectory() as tmp:
    path=Path(tmp)/"room.sqlite3"
    def start(slot):
        s=Station("349513",True,path,slot)
        p,_=s.connect_profile(None,"")
        s.handle(p,["pose",42,0,0,0,0,1.6,0,-.3,1,0,.3,1,0,0,0])
        assert p.zone==42
        return s,p,s.arenas[42]
    s,p,board=start("pier")
    assert not board.tiles
    s.handle(p,["arena",310,0])
    assert board.rev==1 and board.tiles=={310:1}
    assert not board.clear([.5+.54, 0, -2.5+.54])
    assert board.clear([.5+.70, 0, -2.5+.70])
    s.leave(p)
    assert not s.guests and s.arenas[42].tiles=={310:1} and s.arenas[42].rev==1
    s.store.db.close()
    s,p,board=start("pier")
    assert board.rev==1 and board.tiles=={310:1}
    assert not board.clear([.5+.54, 0, -2.5+.54])
    assert board.clear([.5+.70, 0, -2.5+.70])
    other,g,copy=start("pier")
    s.handle(p,["arena",310,1])
    assert other.handle(g,["arena",309,1])==["busy"]
    assert copy.tiles=={310:2} and copy.rev==2
    other.store.db.close()
    with patch.object(s.store,"save_workshop",side_effect=sqlite3.OperationalError()):
        assert s.handle(p,["arena",310,2])==["busy"]
        assert board.rev==2 and board.tiles=={310:2}
    for slot in ("pier-2",None):
        t,_,fresh=start(slot)
        assert fresh.tiles=={} and fresh.rev==0
        t.store.db.close()
    for data in ['{"310":9}','{"350":1}', '{"1":true}', '[]', '{"999":1}', 'not JSON']:
        with s.store.db: s.store.db.execute("UPDATE workshops SET tiles=? WHERE slot='pier'",(data,))
        try: s.store.workshop("pier")
        except ValueError: pass
        else: raise AssertionError(data)
    s.store.db.close()
    print("Workshop: explicit opt-in, restart, isolated slots, revisions, rollback, six corrupt records OK")
