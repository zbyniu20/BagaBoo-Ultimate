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
