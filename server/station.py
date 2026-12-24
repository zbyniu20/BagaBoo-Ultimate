"""Private Station 59 session. Run one instance per session. Optional per-device persistence."""
import argparse
import harbor
import playground
from blackout import Blackout
from convoy import Convoy
from relay import Relay
from pathlib import Path
from profiles import Profiles
from invitations import Invitations
import asyncio
import json
import math
import secrets
import ssl
import time
import struct
import zlib
import sqlite3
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
    compact: bool = False
    buffered: list = field(default_factory=list)
    audio_credit: float = 3.
    source: tuple = ()
    sequence: int = 0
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
    quiet: bool = False
    route: str = ""
    blocked_profiles: set = field(default_factory=set)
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
    profile: int = 0
    owned: int = 1
    vehicle: int = 0
    tuning: int = 0
    missions: int = 0
    wins: int = 0
    noise: float = 0
    speed: float = 0
    style: int = 0
    gagged: bool = False
    excluded: set = field(default_factory=set)
    sign: int = -1
    signed: float = -120
    last_report: float = -120
    reported: int = 0
    foot: bool = False
    heat: float = 0
    pursuit: float = 0
    parking: list = field(default_factory=list)
    patrol: list = field(default_factory=list)
    trail: list = field(default_factory=list)
    loss: int = 0
    started: float = 0
    job: int = 0
    seals: int = 0
    delivered: int = 0
    last_score: list = field(default_factory=list)
    real: int = -1
    hold: float = 0.
    escape: float = 0.


class Station:
    def __init__(self, room, secure=False, database=':memory:', workshop=None):
        self.room = room
        self.relay=Relay()
        self.blackout=Blackout()
        self.arenas={z:playground.Arena(z) for z in playground.ZONES}
        self.invitations=Invitations()
        self.store = Profiles(database)
        self.workshop=workshop
        if workshop is not None:
            board=self.arenas[playground.BUILD]
            board.rev,board.tiles=self.store.workshop(workshop)
        self.require_profile=database!=":memory:"
        self.banned = set()
        self.resumes = {}
        self.alerts = {}
        self.relays = {}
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
        self.raid=harbor.Raid()
        self.contributors = set()
        self.storm=harbor.Raid()
        self.vault=harbor.Raid()
        self.convoy=Convoy()
        self.water_start = time.monotonic()

    def connect_profile(self, link, token):
        if len(self.guests)>=CAP: return None
        result=self.store.lookup(token)
        if not result: return None
        player, data, issued=result
        if player in self.banned or any(p.profile==player for p in self.guests.values()): return None
        g=self.admit(link)
        g.profile=player
        g.blocked_profiles=self.store.mutes(player)
        blocked=self.store.blocked(player)
        for peer in self.guests.values():
            if peer.profile in blocked:
                g.excluded.add(peer.number)
                peer.excluded.add(g.number)
                g.silenced.add(peer.number)
                peer.silenced.add(g.number)
            if peer.profile in g.blocked_profiles: g.silenced.add(peer.number)
            if player in peer.blocked_profiles: peer.silenced.add(g.number)
        for key in ("coins","contracts","owned","vehicle","tuning","missions","wins"):
            if key in data: setattr(g,key,data[key])
        if self.admin is None and self.store.owner()==player:
            self.admin=g
        previous=self.resumes.pop(player,None)
        if previous and previous[0]>time.monotonic():
            g.solved,g.gagged=previous[1:]
        return g,issued

    def common(self):
        now=time.monotonic()
        result={}
        for zone in {p.zone for p in self.guests.values() if 1<=p.zone<=35}:
            team=[p for p in self.guests.values() if p.zone==zone and p.active and not p.hidden and now-p.seen<1.6]
            if any(now-p.decoy<2 for p in team):
                self.alerts.pop(zone,None)
                continue
            candidates=[p for p in team if p.noise>now or p.speed>2.65]
            if candidates:
                target=max(candidates,key=lambda p:(p.noise>now,p.speed,-p.number))
                old=self.alerts.get(zone)
                start=old[0] if old and old[1]>now else now
                self.alerts[zone]=[start,now+1.6,target.position[0],target.position[2],target.number]
            state=self.alerts.get(zone)
            if team and state and state[1]>now:
                start,_,x,z,number=state
                result[str(zone)]=[x,z,min(3,round(max(0,now-start-.52),2)),number]
        return result

    def tide(self):
        return (time.monotonic()-self.water_start)%90

    def crew(self):
        return [p for p in self.guests.values() if p.mode==1 and p.active and p.zone==36]

    def abandon(self,g):
        self.contributors.discard(g.number)
        harbor.detach(self,g)
        g.mode = g.freight = 0
        g.foot=False
        harbor.reset(g)
        g.mileage = 0
        if not self.crew():
            self.banked = 0
            self.contributors.clear()
            self.raid=harbor.Raid()
            self.storm=harbor.Raid()
            self.vault=harbor.Raid()

    def drive(self,g,dt=.1):
        if not g.mode or g.riding: return
        x,_,z = g.position
        if self.tide()>66 and harbor.basin(x,z) and (g.vehicle not in (5,7) or g.foot):
            g.freight = 0
            return
        if g.job:
            harbor.contract(self,g,time.monotonic(),dt)
            return
        if g.foot: return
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
                payees=[p for p in crew if not p.job and (p.number in self.contributors or p.riding in self.contributors)]
                if not payees: return
                for p in payees:
                    p.coins += 900//len(payees)
                    p.contracts += 1
                    p.latest_delivery = 7
                with self.store.db:
                    for p in payees: self.store.persist(p,False)
                self.banked = 0
                self.contributors.clear()
        else:
            g.coins += sum(value for i,value in enumerate((90,160,240)) if payload & (1<<i))
            g.contracts += 1
            g.latest_delivery = payload
            self.store.persist(g)

    def account(self,g):
        unavailable = g.freight
        if g.mode==1:
            unavailable |= self.banked
            for p in self.crew(): unavailable |= p.freight
        team=g.job in harbor.SHARED and g.mode==1
        raid=harbor.shared_job(self,g.job)
        deadline=raid.deadline if team else g.started+harbor.duration(g.job)
        if g.job==6: deadline=self.convoy.deadline
        return ["port",g.mode,g.freight,unavailable,self.banked if g.mode==1 else 0,
                g.coins,g.contracts,g.latest_delivery,g.owned,g.vehicle,g.tuning,g.foot,g.parking,
                g.job,raid.mask if team else g.seals,g.patrol if g.heat else [],g.loss,
                max(0,round(deadline-time.monotonic(),1)) if g.job else 0,
                g.missions,g.wins,g.real,self.convoy.teams.get(g.number,-1),
                self.convoy.score.copy(),self.convoy.started,g.last_score.copy(),round(g.hold,2),round(g.escape,2),round(g.pursuit,2)]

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
        self.invitations.leave(g.number)
        self.relay.leave(g.number)
        if g.profile and g.active:
            self.store.persist(g)
            now=time.monotonic()
            self.resumes={k:v for k,v in self.resumes.items() if v[0]>now}
            self.resumes[g.profile]=(now+120,g.solved.copy(),g.gagged)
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
            self.alerts.clear()
            self.relays.clear()
            self.blackout.reset()
            for zone in playground.ZONES:
                if zone==playground.BUILD and self.workshop is not None: continue
                self.arenas[zone]=playground.Arena(zone)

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
        if self.store.owner() is not None or (g.profile and not self.store.assign(g.profile)):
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

    def mute(self, g, other, value):
        if not other or other is g or (not value and other.number in g.excluded): return
        if value:
            if other.invite==g.number: other.invite=0
            if g.invite==other.number: g.invite=0
            if other.riding==g.number: other.riding=0
            if g.riding==other.number: g.riding=0
        if g.profile and other.profile:
            if value != (other.profile in g.blocked_profiles):
                self.store.mute(g.profile,other.profile,value)
                (g.blocked_profiles.add if value else g.blocked_profiles.discard)(other.profile)
        (g.silenced.add if value else g.silenced.discard)(other.number)

    def handle(self, g, packet):
        if not g.active or self.guests.get(g.number) is not g:
            return
        now = time.monotonic()
        g.rate = min(50, g.rate + (now-g.last)*25)
        g.last = now
        if g.rate < 1:
            return
        g.rate -= 1
        if not isinstance(packet, list) or not packet or not isinstance(packet[0],str):
            return
        op, *args = packet
        if op=="arena" and g.zone in self.arenas:
            board=self.arenas[g.zone]
            if self.workshop is None or g.zone!=playground.BUILD:
                board.action(g,args,self.guests,now)
                return
            rev,previous=board.rev,board.tiles.copy()
            board.action(g,args,self.guests,now)
            if board.rev==rev: return
            try:
                if not self.store.save_workshop(self.workshop,board.rev,board.tiles):
                    board.rev,board.tiles=self.store.workshop(self.workshop)
                    return ["busy"]
            except (sqlite3.Error,ValueError):
                board.rev,board.tiles=rev,previous
                return ["busy"]
            return
        if op=="stream" and args==[1]:
            g.compact=True
            return ["stream",1]
        if op=="quiet" and len(args)==1 and type(args[0]) is bool:
            g.quiet=args[0]
            if g.quiet:
                g.buffered.clear()
                g.listening=False
                self.disembark(g)
                self.invitations.expire(self.guests,now)
            return
        if op=="invite_level": return self.invitations.send(self.guests,g,args,now)
        if op=="answer_level": return self.invitations.answer(self.guests,g,args,now)
        if op=="cup": return self.relay.handle(g,args)
        if op=="look" and len(args)==1 and type(args[0]) is int and 0<=args[0]<201*17*6**4*8**2:
            g.style=args[0]
            return
        if op=="sign" and len(args)==1 and type(args[0]) is int and 0<=args[0]<10:
            if not g.quiet and not g.hidden and g.pose and now-g.signed>=2.5:
                g.sign,g.signed=args[0],now
            return
        if op=="block" and len(args)==1 and type(args[0]) is int:
            other=self.guests.get(args[0])
            if not other or other is g or not (other.profile and g.profile): return ["safety_error"]
            try:
                self.store.exclude(g.profile,other.profile)
                for a,b in [(g,other),(other,g)]:
                    a.excluded.add(b.number)
                    self.mute(a,b,True)
            except sqlite3.Error:
                return ["safety_error"]
            self.invitations.expire(self.guests,now)
            return ["blocked",other.number]
        if op=="report":
            if len(args) not in (1,2) or not all(type(v) is int for v in args): return ["safety_error"]
            other=self.guests.get(args[0])
            reason=args[1] if len(args)==2 else 0
            if not other or other is g or reason not in range(3) or now-g.last_report<30: return ["safety_error"]
            try:
                self.mute(g,other,True)
                self.store.file_report(g.profile,other.profile,reason,g.zone)
            except sqlite3.Error:
                return ["safety_error"]
            other.reported+=1
            g.last_report=now
            return ["reported",other.number]
        if op=="gag" and self.admin is g and len(args)==1 and type(args[0]) is int:
            other=self.guests.get(args[0])
            if other and other is not g:
                other.gagged=not other.gagged
                other.buffered.clear()
                return ["moderated",other.number,other.gagged]
            return
        if op=="review" and self.admin is g:
            return ["reports",[[p.number,p.reported,p.gagged] for p in self.guests.values() if p.reported or p.gagged]]
        if op=="sound" and not args and 1<=g.zone<=35 and not g.hidden:
            g.noise=now+.44
            return
        if op=="relay" and not args and 1<=g.zone<=35 and not g.hidden and now-g.seen<1 and g.pose:
            if math.hypot(g.position[0]+.84,g.position[2]+.32)<1.9 and self.relays.get(g.zone,0)<=now:
                self.relays[g.zone]=now+25
                return ["lit",g.zone]
            return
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
                    if target.profile: self.banned.add(target.profile)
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
            g.listening = args[0] and not g.quiet
            return
        if op == "mute" and len(args)==2 and type(args[0]) is int and type(args[1]) is bool:
            self.mute(g,self.guests.get(args[0]),args[1])
            return
        if op in ("park","vehicle","mission","tune","rescue"):
            return harbor.command(self,g,op,args,now)
        if op=="drive" and len(args)==1 and type(args[0]) is int and args[0] in (1,2) and 6 in g.solved:
            if g.mode and (g.freight or g.riding or g.foot or g.job or math.hypot(g.position[0],g.position[2])>2):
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
            if (g.quiet or other.quiet or other.number in g.silenced or g.number in other.silenced or
                    other.job in (6,7) or g.job in (6,7) or other.foot or g.foot or other.riding or g.riding or (other.invite==g.number and g.freight) or math.dist(g.position,other.position)>4 or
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
        route = ""
        if op == "pose" and len(args)==16 and args[0]==37:
            route = args.pop()
            if not isinstance(route,str) or not 7<=len(route)<=19 or not route.isascii() or not route.isdigit():
                return
        if op == "pose" and len(args)==15:
            zone, *values = args
            if type(zone) is not int or not (-1<=zone<=36 or zone==38 or zone in self.arenas or (zone==37 and route)):
                return
            if 30<=zone<=36 and zone-30 not in g.solved:
                return
            if not all(type(v) in (float,int) and abs(v)<=(432 if zone==36 and i in (0,2) else 90)
                       and math.isfinite(v) for i,v in enumerate(values)):
                return
            if any(abs(x)>3 for x in values[3:-2]) or any(abs(x)>3.15 for x in values[-2:]):
                return
            if zone in self.arenas:
                arena=self.arenas[zone]
                if not arena.accept(g,values[:3],now): return
                if g.zone==zone and arena.locked(g,now): values[:3]=g.position
            if zone==38:
                if not self.blackout.accept(g,values[:3],now): return
                if g.number in self.blackout.caught: values[:3]=g.position
            if zone==36:
                x,_,z=values[:3]
                if not g.riding and not harbor.accessible(x,z,g.foot): return
                if g.zone!=36 and math.hypot(x,z)>2: return
                if not g.riding and g.zone==36:
                    dist=math.dist((g.position[0],g.position[2]),(x,z))
                    limit=3.5 if g.foot else harbor.LIMIT[g.vehicle]+(1.7 if g.tuning&1 else 1.)
                    # Carry at most four metres of spare movement. A missed update
                    # may also cover the distance actually driven during the gap.
                    elapsed=max(0,now-g.seen)
                    available=min(4+limit*max(0,elapsed-.25),g.travel_budget+limit*min(1.,elapsed))
                    if dist > available:
                        if math.hypot(x,z)>2 or not (self.tide()>65 and abs(g.position[0])<34 and -69<g.position[2]<-25):
                            if elapsed>1.5 and g.mode:
                                # Reuse the empty garage recovery, never credit a skip.
                                g.seen=now
                                g.travel_budget=2
                                return harbor.command(self,g,"rescue",[],now)
                            return
                        g.foot=False
                        harbor.detach(self,g)
                        harbor.reset(g)
                        g.freight = 0
                        g.mileage = 0
                        g.position=[0,0,0]
                    else:
                        g.travel_budget = min(4,available-dist)
                        g.mileage += dist
            interval=min(.4,max(0.,now-g.seen))
            g.speed=math.dist(values[:3],g.position)/max(.04,now-g.seen) if zone==g.zone and g.seen else 0
            if zone!=g.zone or route!=g.route:
                g.buffered.clear()
                g.noise=0
                self.relay.leave(g.number)
                if g.zone==36: self.abandon(g)
                self.disembark(g)
                g.echo_at = []
            if g.riding:
                values[:3]=self.guests[g.riding].position
            if not g.riding and zone == g.zone and route == g.route and g.seen and math.dist(g.position,values[:3]) > 1+min(5,now-g.seen)*(12 if zone==36 else (7 if g.sprint else 4)):
                # Checkpoint respawns must converge instead of leaving frozen ghosts.
                if now-g.seen<1.5: return
            g.seen, g.zone, g.position, g.pose = now, zone, values[:3], values[3:-1]
            g.route = route
            g.driver_yaw = values[-1]
            if zone==36: self.drive(g,interval)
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
        self.invitations.expire(self.guests,time.monotonic())
        self.convoy.update(self,time.monotonic())
        self.blackout.update(self.guests,time.monotonic())
        for arena in self.arenas.values(): arena.update(self.guests,time.monotonic())
        # No private clues, pairing codes, network addresses or microphone data.
        actors = [[g.number,g.zone,g.position,g.pose,g is self.admin,g.giant,g.riding,g.invite,
                   g.echo_at if time.monotonic()-g.decoy<2 else [],g.driver_yaw,g.mode,g.style,g.vehicle,g.foot,g.heat,g.real if g.job==5 and not g.seals else -1,self.convoy.teams.get(g.number,-1),g.sign if not g.quiet and time.monotonic()-g.signed<2.4 else -1]
                  for g in self.guests.values() if not g.hidden and g.active]
        return ["room", self.cycle,self.score(),len(self.notes),self.last_member,
                self.last_win,len(self.guests),actors,round(self.tide(),3),self.common(),[k for k,v in self.relays.items() if v>time.monotonic()],self.relay.snapshot()]

    def blind(self,g,now):
        arena=self.arenas[playground.HIDE]
        return (g.zone==playground.HIDE and arena.phase==2 and now<arena.release
                and arena.groups.get(g.number)==0)

    async def voice(self, speaker, data):
        now = time.monotonic()
        if (len(data)!=480 or speaker.gagged or speaker.quiet or not speaker.active or speaker.hidden or not speaker.pose
                or now-speaker.seen>2 or (not speaker.compact and now-speaker.sent<.024)):
            return
        # Permit a brief burst after delayed delivery, capped at 25 frames/s.
        if speaker.compact:
            credit=min(3.,speaker.audio_credit+25.*(now-speaker.sent))
            if credit<1.: return
            speaker.audio_credit=credit-1.
        speaker.sent = now
        speaker.spoken = now
        # Buffer up to three 40 ms frames per speaker. Never carry audio into another zone.
        if speaker.compact:
            if speaker.source!=(speaker.zone,speaker.route): speaker.buffered.clear()
            speaker.buffered.append((now,data))
            del speaker.buffered[:-3]
            speaker.source=(speaker.zone,speaker.route)
            return
        frame = speaker.number.to_bytes(4,"little") + data
        for g in list(self.guests.values()):
            if (not g.listening or self.blind(g,now) or g is speaker or speaker.zone != g.zone or speaker.route != g.route or
                    g.quiet or g.number in speaker.silenced or speaker.number in g.silenced or not g.pose or now-g.seen>2):
                continue
            nearby = sorted((math.dist(g.position,p.position),p.number)
                for p in self.guests.values() if p is not g and p.zone==g.zone and p.route==g.route
                and now-p.spoken<.25 and not p.hidden and not p.quiet and g.number not in p.silenced and p.number not in g.silenced)
            if (speaker.number in [number for dist,number in nearby[:4] if dist < 14]
                    and g.link.transport.get_write_buffer_size()<16384):
                try:
                    await asyncio.wait_for(g.link.send(frame),.03)
                except (ConnectionClosed,TimeoutError):
                    continue

    async def flush_audio(self):
        now=time.monotonic()
        frames={}
        for p in self.guests.values():
            if not p.buffered: continue
            queue,p.buffered=p.buffered,[]
            if (p.source!=(p.zone,p.route) or p.hidden or p.quiet or p.gagged or not p.active
                    or now-p.sent>.12 or now-p.seen>2): continue
            frames[p.number]=[struct.pack("<I",p.number)+data for stamp,data in queue if now-stamp<=.12]
        if not frames: return
        async def route(g):
            try:
                if not g.active or not g.listening or g.quiet or self.blind(g,now) or not g.pose or now-g.seen>2 or g.link.transport.get_write_buffer_size()>16384: return
                near=sorted((math.dist(g.position,p.position),p.number) for p in self.guests.values()
                    if p is not g and p.zone==g.zone and p.route==g.route and p.active and not p.gagged
                    and now-p.spoken<.25 and not p.hidden and not p.quiet and g.number not in p.silenced and p.number not in g.silenced)
                streams=[frames[n] for d,n in near[:4] if d<14 and n in frames]
                if not streams: return
                async with asyncio.timeout(.03):
                    for i in range(max(map(len,streams))):
                        chosen=[queue[i] for queue in streams if i<len(queue)]
                        if g.compact:
                            g.sequence=(g.sequence+1)&65535
                            await g.link.send(b"V4"+struct.pack("<H",g.sequence)+b"".join(chosen))
                        else:
                            for raw in chosen: await g.link.send(raw)
            except (TimeoutError,ConnectionClosed): pass
        await asyncio.gather(*(route(g) for g in list(self.guests.values())))

    async def audio_loop(self):
        deadline=time.monotonic()
        while True:
            deadline=max(time.monotonic(),deadline+.04)
            await asyncio.sleep(max(0,deadline-time.monotonic()))
            await self.flush_audio()

    async def session(self, ws):
        # No trusted age/consent verifier yet. Do not expose a network listener.
        if not ws.remote_address or ws.remote_address[0] not in ("127.0.0.1","::1") or ws.request.headers.get_all("Origin"):
            await ws.close(4003,"Local QA only")
            return
        try:
            hello = json.loads(await asyncio.wait_for(ws.recv(), 6))
            identified=isinstance(hello,list) and len(hello)==4
            if (self.require_profile and not identified) or (hello[:3] if identified else hello) != ["hello",VERSION,self.room]:
                await ws.close(4001, "Room or version mismatch")
                return
            issued=""
            if identified and len(self.guests)<CAP:
                linked=self.connect_profile(ws,hello[3])
                if not linked:
                    await ws.close(4004,"Profile unavailable")
                    return
                g,issued=linked
            else:
                g = self.admit(ws)
            if not g:
                await ws.close(4002, "Room full")
                return
            try:
                welcome=["welcome",g.number,self.last_win]
                if identified:
                    welcome.extend([issued,g.profile,sorted(g.solved),self.admin is g])
                await ws.send(json.dumps(welcome))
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

    def view(self, guest, snapshot, private=None, clock=None):
        now=time.monotonic() if clock is None else clock
        # Never publish a private route number or another profile's mute list.
        msg=snapshot.copy()
        # The grace period is enforced on the wire, including for other zones.
        hiding=self.arenas[playground.HIDE].phase==2 and now<self.arenas[playground.HIDE].release
        protect=hiding and (guest.zone!=playground.HIDE or self.blind(guest,now))
        msg[7]=[row for row in msg[7] if row[0] not in guest.excluded and self.guests[row[0]].route==guest.route and
                (not protect or row[1]!=playground.HIDE or row[0]==guest.number)]
        msg.append(sorted(guest.silenced))
        msg.append(private or self.invitations.private(guest,time.monotonic()))
        msg.append([p.number for p in self.guests.values() if p.active and not p.hidden and p.number not in guest.excluded])
        if guest.zone in self.arenas: msg.append(self.arenas[guest.zone].state(now))
        if guest.zone==38: msg.append(self.blackout.state(time.monotonic()))
        return json.dumps(msg,separators=(',',':'))

    async def deliver(self, guest, raw):
        if guest.link.transport.get_write_buffer_size() > 32768: return
        try:
            async with asyncio.timeout(.05): await guest.link.send(raw)
            if guest.mode and guest.zone==36 and guest.active:
                async with asyncio.timeout(.05): await guest.link.send(json.dumps(self.account(guest)))
        except (ConnectionClosed,TimeoutError):
            return

    async def snapshots(self):
        task=asyncio.create_task(self.audio_loop())
        try:
            await self.state_loop()
        finally:
            task.cancel()
            await asyncio.gather(task,return_exceptions=True)

    @staticmethod
    def compact_frame(raw):
        data=raw.encode()
        if not 256<=len(data)<=65535: return raw
        packed=b"Z4"+struct.pack("<I",len(data))+zlib.compress(data,1)
        return packed if len(packed)<len(data) else raw

    async def state_loop(self):
        # One outstanding send per connection. Skip an obsolete update rather
        # than waiting for the slowest socket before generating the next one.
        pending={}
        deadline=time.monotonic()
        try:
            while True:
                deadline=max(time.monotonic(),deadline+.1)
                await asyncio.sleep(max(0,deadline-time.monotonic()))
                for n,task in list(pending.items()):
                    if task.done():
                        pending.pop(n)
                        task.result()
                if not self.guests: continue
                snapshot=self.snapshot()
                packets={}
                now=time.monotonic()
                for guest in self.guests.values():
                    if guest.number in pending or not guest.active: continue
                    private=self.invitations.private(guest,now)
                    key=(guest.compact,guest.zone if guest.zone>=38 else 0,
                         guest.number if self.blind(guest,now) else 0,
                         guest.route,frozenset(guest.excluded),frozenset(guest.silenced),tuple(private[0]),tuple(private[1]))
                    if key not in packets:
                        raw=self.view(guest,snapshot,private,now)
                        packets[key]=self.compact_frame(raw) if guest.compact else raw
                    pending[guest.number]=asyncio.create_task(self.deliver(guest,packets[key]))
        finally:
            for task in pending.values(): task.cancel()
            await asyncio.gather(*pending.values(),return_exceptions=True)


async def run(opts):
    ctx = None
    local = opts.bind in ("127.0.0.1","::1")
    if not local: raise SystemExit("Local QA only until authorization is verified")
    if opts.cert and opts.key:
        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        ctx.load_cert_chain(opts.cert,opts.key)
    if not local and not ctx:
        raise SystemExit("Use a trusted TLS certificate and --key for non-loopback sessions")
    state = Station(opts.room or f"{secrets.randbelow(10**6):06}", local or bool(ctx),opts.database,opts.workshop)
    async with serve(state.session,opts.bind,opts.port,ssl=ctx,max_size=1024,compression=None,open_timeout=5):
        print("Private room",state.room,flush=True)
        if opts.pair and state.store.owner() is None:
            import sys
            if not sys.stdout.isatty():
                raise SystemExit("Use a private interactive console for pairing")
            print("BoyIsGamer • 120 s • one use",state.issue(),flush=True)
        await state.snapshots()


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--database", default=str(Path.home()/".station59"/"players.sqlite3"))
    parser.add_argument("--workshop",help="Persist a named shared build board in the host database")
    parser.add_argument("--bind",default="127.0.0.1")
    parser.add_argument("--port",default=18559,type=int)
    parser.add_argument("--cert")
    parser.add_argument("--key")
    parser.add_argument("--room",type=lambda s: s if len(s)==6 and s.isdigit() else parser.error("Six digits required"))
    parser.add_argument("--pair",action="store_true")
    asyncio.run(run(parser.parse_args()))
