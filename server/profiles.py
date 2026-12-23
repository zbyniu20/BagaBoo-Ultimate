"""Private host profiles. Never send ownership data in room snapshots."""
from pathlib import Path
import hashlib
import json
import secrets
import sqlite3


class Profiles:
    def __init__(self, path=":memory:"):
        if path != ":memory:":
            folder = Path(path).parent
            folder.mkdir(mode=0o700, parents=True, exist_ok=True)
        self.db = sqlite3.connect(path)
        self.db.executescript("""
        CREATE TABLE IF NOT EXISTS profiles (
            id INTEGER PRIMARY KEY, digest TEXT UNIQUE NOT NULL, state TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS muted (
            listener INTEGER NOT NULL, speaker INTEGER NOT NULL,
            PRIMARY KEY(listener,speaker)
        );
        CREATE TABLE IF NOT EXISTS owner (singleton INTEGER PRIMARY KEY CHECK(singleton=1), player INTEGER);
        """)
        if path != ":memory:":
            Path(path).chmod(0o600)

    def lookup(self, code):
        if not isinstance(code, str) or (code and (len(code)!=64 or not code.isascii())):
            return None
        new = not code
        if new:
            code = secrets.token_hex(32)
        digest = hashlib.sha256(code.encode()).hexdigest()
        if new:
            with self.db:
                self.db.execute("INSERT INTO profiles(digest,state) VALUES(?,?)",(digest,"{}"))
        row = self.db.execute("SELECT id,state FROM profiles WHERE digest=?",(digest,)).fetchone()
        if row is not None:
            return row[0], json.loads(row[1]), code if new else ""

    def owner(self):
        row = self.db.execute("SELECT player FROM owner WHERE singleton=1").fetchone()
        return row[0] if row else None

    def assign(self, player):
        with self.db:
            self.db.execute("INSERT OR IGNORE INTO owner VALUES(1,?)",(player,))
        return self.owner()==player

    def persist(self, guest, commit=True):
        if not guest.profile: return
        data = {key:getattr(guest,key) for key in ("coins","contracts","owned","vehicle","tuning","missions","wins")}
        self.db.execute("UPDATE profiles SET state=? WHERE id=?", (json.dumps(data),guest.profile))
        if commit: self.db.commit()

    def mutes(self, player):
        return {r[0] for r in self.db.execute("SELECT speaker FROM muted WHERE listener=?", (player,))}

    def mute(self, player, other, value):
        with self.db:
            self.db.execute("INSERT OR IGNORE INTO muted VALUES(?,?)" if value else
                            "DELETE FROM muted WHERE listener=? AND speaker=?", (player,other))

    def workshop(self,slot):
        if not (isinstance(slot,str) and slot.isascii() and 1<=len(slot)<=32
                and all(c.isalnum() or c in "_-" for c in slot)):
            raise ValueError("Use 1–32 ASCII letters, numbers, - or _ for --workshop")
        self.db.execute("""CREATE TABLE IF NOT EXISTS workshops(
            slot TEXT PRIMARY KEY, rev INTEGER NOT NULL, tiles TEXT NOT NULL)""")
        with self.db:
            self.db.execute("INSERT OR IGNORE INTO workshops VALUES(?,0,'{}')",(slot,))
        rev,raw=self.db.execute("SELECT rev,tiles FROM workshops WHERE slot=?",(slot,)).fetchone()
        data=json.loads(raw)
        if type(rev) is not int or not 0<=rev<2**53 or not isinstance(data,dict) or len(data)>80:
            raise ValueError("Invalid workshop data")
        tiles={}
        for key,height in data.items():
            if not key.isascii() or not key.isdecimal() or len(key)>3 or str(int(key))!=key:
                raise ValueError("Invalid workshop cell")
            i=int(key)
            if (i>=400 or type(height) is not int or not 1<=height<=3 or
                    (i%20-9.5)**2+(i//20-17.5)**2<1.6**2):
                raise ValueError("Invalid workshop layout")
            tiles[i]=height
        return rev,tiles

    def save_workshop(self,slot,rev,tiles):
        # A concurrent host cannot overwrite a newer board.
        with self.db:
            updated=self.db.execute("UPDATE workshops SET rev=?,tiles=? WHERE slot=? AND rev=?",
                                    (rev,json.dumps(tiles,separators=(',',':')),slot,rev-1))
            return updated.rowcount==1
