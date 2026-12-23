"""Private Station 59 session. Run one instance per session. No account services."""
import argparse
import asyncio
import json
import math
import secrets
import ssl
import time
from dataclasses import dataclass, field
from websockets.asyncio.server import serve
from websockets.exceptions import ConnectionClosed

CAP = 30
ADMIN = "BoyIsGamer"
VERSION = 3
DEPOTS = ((-12,-12),(12,-24),(0,-36))


@dataclass
class Guest:
    link: object
    number: int
    position: list = field(default_factory=lambda: [0, 0, 0])
    zone: int = -1
    gate: int = -1
    step: int = 0
    code: str = ""
    solved: set = field(default_factory=set)
    giant: bool = False
    hidden: bool = False
    sprint: bool = False
    last: float = field(default_factory=time.monotonic)
    rate: float = 50
    last_note: float = 0
    seen: float = 0
    active: bool = True
    pose: list = field(default_factory=list)
    listening: bool = False
    silenced: set = field(default_factory=set)
    spoken: float = 0
    sent: float = 0
    riding: int = 0
    decoy: float = 0
    mode: int = 0
    freight: int = 0
    coins: int = 0
    contracts: int = 0
    banked: int = 0
    mileage: float = 0
    driver_yaw: float = 0
    travel_budget: float = 2
    latest_delivery: int = 0
    echo_at: list = field(default_factory=list)
    invite: int = 0


class Station:
    def __init__(self, room, secure=False):
        self.room = room
        self.secure = secure
        self.guests = {}
        self.serial = 0
        self.admin = None
        self.pin = None
        self.codes = set()
        self.cycle = 1
        self.notes = []
        self.last_win = 0
        self.last_member = 0
        self.attempts = 0
        self.banked = 0
        self.contributors = set()
        self.water_start = time.monotonic()

    def tide(self):
        return (time.monotonic()-self.water_start)%90

    def crew(self):
        return [p for p in self.guests.values() if p.mode==1 and p.active and p.zone==36]

    def abandon(self,g):
        self.contributors.discard(g.number)
        g.mode = g.freight = 0
        g.mileage = 0
        if not self.crew():
            self.banked = 0
            self.contributors.clear()

    def drive(self,g):
        if not g.mode or g.riding: return
        x,_,z = g.position
        if self.tide()>66 and z < -29:
            g.freight = 0
            return
        together = g.mode==1
        unavailable = self.banked if together else 0
        for p in (self.crew() if together else [g]):
            unavailable |= p.freight
        for i,depot in enumerate(DEPOTS):
            if not unavailable & (1<<i) and math.dist((x,z),depot)<2:
                g.freight |= 1<<i
        if not g.freight or math.hypot(x,z)>=2 or g.mileage<24: return
        payload,g.freight = g.freight,0
        g.mileage = 0
        if together:
            self.banked |= payload
            self.contributors.add(g.number)
            if self.banked==7:
                crew=self.crew()
                # Active couriers and their passengers share one pot once.
                payees=[p for p in crew if p.number in self.contributors or p.riding in self.contributors]
                for p in payees:
                    p.coins += 900//len(payees)
                    p.contracts += 1
                    p.latest_delivery = 7
                self.banked = 0
                self.contributors.clear()
        else:
            g.coins += sum(value for i,value in enumerate((90,160,240)) if payload & (1<<i))
            g.contracts += 1
            g.latest_delivery = payload

    def account(self,g):
        unavailable = g.freight
        if g.mode==1:
            unavailable |= self.banked
            for p in self.crew(): unavailable |= p.freight
        return ["port",g.mode,g.freight,unavailable,self.banked if g.mode==1 else 0,
                g.coins,g.contracts,g.latest_delivery]

    def issue(self):
        # Console only. Never sent to a guest. Reissue revokes the previous PIN.
        self.pin = (f"{secrets.randbelow(10**10):010}", time.monotonic()+120)
        self.attempts = 0
        return self.pin[0]

    def admit(self, link):
        if len(self.guests) >= CAP:
            return None
        self.serial += 1
        g = Guest(link, self.serial)
        self.guests[g.number] = g
        return g

    def leave(self, g):
        if self.admin is g:
            self.admin = None
        self.disembark(g)
        self.abandon(g)
        self.guests.pop(g.number, None)
        for p in self.guests.values():
            p.silenced.discard(g.number)
        if not self.guests:
            self.notes.clear()
            self.last_member = 0
            self.cycle += 1
            self.codes.clear()

    def disembark(self, guest):
        guest.riding = guest.invite = 0
        for p in self.guests.values():
            if p.riding == guest.number: p.riding = 0
            if p.invite == guest.number: p.invite = 0

    def register(self, g, pin):
        if not self.secure or self.admin or not self.pin or self.attempts >= 5:
            return False
        self.attempts += 1
        if time.monotonic() > self.pin[1] or not isinstance(pin, str) or not pin.isascii():
            return False
        if not secrets.compare_digest(pin, self.pin[0]):
            return False
        self.pin = None
        self.admin = g
        return True

    def puzzle(self, g, door):
        if g.gate != door or g.step == 6:
            # Size at least 7**6. Keep bounded history in long-running rooms.
            if len(self.codes) > 4000:
                self.codes = {p.code for p in self.guests.values()}
            digits = '2345678' if door in (2, 5) else ('1234567' if door == 1 else '12345678')
            while True:
                seq = ''.join(secrets.choice(digits) for _ in range(6))
                if seq not in self.codes:
                    break
            self.codes.add(seq)
            g.gate, g.code, g.step = door, seq, 0
        return ["puzzle", door, g.code, g.step]

    def handle(self, g, packet):
        if not g.active or self.guests.get(g.number) is not g:
            return
        now = time.monotonic()
        g.rate = min(50, g.rate + (now-g.last)*25)
        g.last = now
        if g.rate < 1:
            return
        g.rate -= 1
        if not isinstance(packet, list) or not packet:
            return
        op, *args = packet
        if op == "pair" and len(args)==1:
            return ["role", ADMIN if self.register(g, args[0]) or self.admin is g else ""]
        if op in ("giant", "hidden", "sprint", "kick"):
            if self.admin is not g:
                return ["denied"]
            if op == "kick":
                if len(args)!=1 or type(args[0]) is not int:
                    return
                target = self.guests.get(args[0])
                if target and target is not g:
                    target.active = False
                    asyncio.create_task(target.link.close(4003, "Removed by BoyIsGamer"))
                return
            if op=="hidden": self.disembark(g)
            setattr(g, op, not getattr(g, op))
            return ["powers", g.giant, g.hidden, g.sprint]
        if op == "ask" and len(args)==1 and type(args[0]) is int and 0<=args[0]<7:
            return self.puzzle(g, args[0])
        if op == "digit" and len(args)==3 and all(type(i) is int for i in args):
            door, index, digit = args
            if door == g.gate and door>=0 and index == g.step and index<6:
                if str(digit) == g.code[index]:
                    g.step += 1
                    if g.step==6:
                        g.solved.add(door)
                return ["step", door, g.step]
        if op == "listen" and len(args)==1 and type(args[0]) is bool:
            g.listening = args[0]
            return
        if op == "mute" and len(args)==2 and type(args[0]) is int and type(args[1]) is bool:
            if args[0] in self.guests:
                (g.silenced.add if args[1] else g.silenced.discard)(args[0])
            return
        if op=="drive" and len(args)==1 and type(args[0]) is int and args[0] in (1,2) and 6 in g.solved:
            if g.mode and (g.freight or g.riding or math.hypot(g.position[0],g.position[2])>2):
                return ["busy"]
            if g.mode!=args[0]:
                self.abandon(g)
                g.mode=args[0]
            return self.account(g)
        if op == "ride" and len(args)==1 and type(args[0]) is int and g.zone==36:
            if args[0]==0:
                self.disembark(g)
                return ["seat",0]
            other = self.guests.get(args[0])
            if not other or other is g or other.zone!=36 or g.hidden or other.hidden:
                return ["seat",-1]
            if (other.riding or g.riding or (other.invite==g.number and g.freight) or math.dist(g.position,other.position)>4 or
                    any(p.riding in (g.number,other.number) for p in self.guests.values())):
                return ["seat",-1]
            if other.invite==g.number:
                g.riding = other.number
                g.invite = other.invite = 0
                return ["seat",g.riding]
            g.invite = other.number
            return ["seat",-2]
        if op=="echo" and not args and 1<=g.zone<=35 and not g.hidden and g.pose and now-g.seen<1 and now-g.decoy>=4:
            g.decoy = now
            g.echo_at = g.position.copy()
            return ["lure",g.zone]
        if op == "pose" and len(args)==15:
            zone, *values = args
            if type(zone) is not int or not -1<=zone<=36:
                return
            if zone>=30 and zone-30 not in g.solved:
                return
            if not all(type(v) in (float,int) and -90 <= v <= 90 and math.isfinite(v) for v in values):
                return
            if any(abs(x)>3 for x in values[3:-2]) or any(abs(x)>3.15 for x in values[-2:]):
                return
            if zone==36:
                x,_,z=values[:3]
                if not g.riding and (abs(x)>16.01 or not -40.01<=z<=4.01 or
                        (abs((x+6)%12-6)>3.61 and abs((z+6)%12-6)>3.61)): return
                if g.zone!=36 and math.hypot(x,z)>2: return
                if not g.riding and g.zone==36:
                    dist=math.dist((g.position[0],g.position[2]),(x,z))
                    g.travel_budget=min(3,g.travel_budget+10*max(0,now-g.seen))
                    if dist > g.travel_budget:
                        if math.hypot(x,z)>2: return
                        g.freight = 0
                        g.mileage = 0
                    else:
                        g.travel_budget -= dist
                        g.mileage += dist
            if zone!=g.zone:
                if g.zone==36: self.abandon(g)
                self.disembark(g)
                g.echo_at = []
            if g.riding:
                values[:3]=self.guests[g.riding].position
            if not g.riding and zone == g.zone and g.seen and math.dist(g.position,values[:3]) > 1+min(5,now-g.seen)*(12 if zone==36 else (7 if g.sprint else 4)):
                # Checkpoint respawns must converge instead of leaving frozen ghosts.
                if now-g.seen<1.5: return
            g.seen, g.zone, g.position, g.pose = now, zone, values[:3], values[3:-1]
            g.driver_yaw = values[-1]
            if zone==36: self.drive(g)
        if op == "note" and len(args)==2 and all(type(x) is int for x in args):
            # The ensemble in the station is a shared objective. One note per beat.
            cycle, note = args
            if g.zone != -1 or cycle != self.cycle or not 0<=note<6 or now-g.last_note<.14:
                return
            g.last_note = now
            if note != self.score()[len(self.notes)]:
                return ["wrong"]
            self.notes.append(note)
            self.last_member = g.number
            if len(self.notes)==6:
                self.last_win = self.cycle
                self.cycle += 1
                self.notes.clear()
            return ["heard", self.cycle, len(self.notes)]

    def score(self):
        return [(self.cycle + i) % 6 for i in (0,2,4,1,5,3)]

    def snapshot(self):
        # No private clues, pairing codes, network addresses or microphone data.
        actors = [[g.number,g.zone,g.position,g.pose,g is self.admin,g.giant,g.riding,g.invite,
                   g.echo_at if time.monotonic()-g.decoy<2 else [],g.driver_yaw,g.mode]
                  for g in self.guests.values() if not g.hidden and g.active]
        return ["room", self.cycle,self.score(),len(self.notes),self.last_member,
                self.last_win,len(self.guests),actors,round(self.tide(),3)]

    async def voice(self, speaker, data):
        now = time.monotonic()
        if (len(data)!=480 or not speaker.active or speaker.hidden or not speaker.pose
                or now-speaker.sent<.024 or now-speaker.seen>2):
            return
        speaker.sent = now
        speaker.spoken = now
        frame = speaker.number.to_bytes(4,"little") + data
        for g in list(self.guests.values()):
            if (not g.listening or g is speaker or speaker.zone != g.zone or
                    speaker.number in g.silenced or not g.pose or now-g.seen>2):
                continue
            nearby = sorted((math.dist(g.position,p.position),p.number)
                for p in self.guests.values() if p is not g and p.zone==g.zone
                and now-p.spoken<.25 and not p.hidden and p.number not in g.silenced)
            if (speaker.number in [number for dist,number in nearby[:4] if dist < 14]
                    and g.link.transport.get_write_buffer_size()<16384):
                try:
                    await asyncio.wait_for(g.link.send(frame),.03)
                except (ConnectionClosed,TimeoutError):
                    continue

    async def session(self, ws):
        try:
            hello = json.loads(await asyncio.wait_for(ws.recv(), 6))
            if hello != ["hello",VERSION,self.room]:
                await ws.close(4001, "Room or version mismatch")
                return
            g = self.admit(ws)
            if not g:
                await ws.close(4002, "Room full")
                return
            try:
                await ws.send(json.dumps(["welcome",g.number,self.last_win]))
                async for raw in ws:
                    if isinstance(raw,bytes):
                        await self.voice(g,raw)
                        continue
                    result = self.handle(g,json.loads(raw))
                    if result:
                        await ws.send(json.dumps(result))
            finally:
                self.leave(g)
        except (ValueError,TypeError,TimeoutError,RecursionError,ConnectionClosed):
            return

    async def snapshots(self):
        while True:
            await asyncio.sleep(.1)
            if not self.guests:
                continue
            raw = json.dumps(self.snapshot(),separators=(',',':'))
            for guest in list(self.guests.values()):
                if guest.link.transport.get_write_buffer_size() > 32768:
                    continue
                try:
                    await asyncio.wait_for(guest.link.send(raw), .05)
                    if guest.mode and guest.zone==36:
                        await asyncio.wait_for(guest.link.send(json.dumps(self.account(guest))),.05)
                except (ConnectionClosed,TimeoutError):
                    continue


async def run(opts):
    ctx = None
    local = opts.bind in ("127.0.0.1","::1")
    if opts.cert and opts.key:
        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        ctx.load_cert_chain(opts.cert,opts.key)
    if not local and not ctx:
        raise SystemExit("Use a trusted TLS certificate and --key for non-loopback sessions")
    state = Station(opts.room or f"{secrets.randbelow(10**6):06}", local or bool(ctx))
    async with serve(state.session,opts.bind,opts.port,ssl=ctx,max_size=1024,compression=None,open_timeout=5):
        print("Private room",state.room,flush=True)
        if opts.pair:
            import sys
            if not sys.stdout.isatty():
                raise SystemExit("Use a private interactive console for pairing")
            print("BoyIsGamer • 120 s • one use",state.issue(),flush=True)
        await state.snapshots()


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--bind",default="127.0.0.1")
    parser.add_argument("--port",default=18559,type=int)
    parser.add_argument("--cert")
    parser.add_argument("--key")
    parser.add_argument("--room",type=lambda s: s if len(s)==6 and s.isdigit() else parser.error("Six digits required"))
    parser.add_argument("--pair",action="store_true")
    asyncio.run(run(parser.parse_args()))
