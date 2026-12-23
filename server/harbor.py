"""Contract rules for the private room. Only the server grants money."""
import math
from dataclasses import dataclass, field

PRICE = (0, 180, 310, 460, 580, 820)
MODS = (125, 180, 240)
LIMIT = (9., 11., 8.6, 8., 7.6, 7.)
POINTS = {1: ((-24,-12),), 2: ((24,-24), (12,-48)), 3: ((-24,-36),(24,-48),(0,-60))}
PRIZE = (0, 190, 450, 1200)


@dataclass
class Raid:
    mask: int = 0
    members: set = field(default_factory=set)
    deadline: float = 0


def reset(g):
    g.job = g.seals = 0
    g.pursuit = g.heat = 0.
    g.patrol = []
    g.started = 0.


def garage(g):
    return g.zone==36 and g.mode and not g.foot and not g.riding and not g.freight and math.hypot(g.position[0],g.position[2])<2


def command(server, g, op, args, now):
    if not g.mode or g.zone!=36 or g.riding: return ["busy"]
    if op=="park" and not args:
        if any(other.riding==g.number for other in server.guests.values()): return ["busy"]
        if g.foot:
            if math.dist(g.parking,g.position)>2.6: return ["walk"]
            g.foot=False
        elif g.speed<.65:
            g.parking=g.position.copy()
            g.foot=True
        else: return ["brake"]
        return server.account(g)
    if op=="rescue" and not args:
        server.disembark(g)
        server.raid.members.discard(g.number)
        g.foot=False
        g.freight=g.mileage=0
        g.position=[0,0,0]
        reset(g)
        return ["home"]
    if len(args)!=1 or type(args[0]) is not int or not garage(g): return ["busy"]
    item=args[0]
    if op=="mission" and 0<=item<=3:
        if g.job: server.raid.members.discard(g.number)
        reset(g)
        g.started=now
        g.job=item
        if item==3 and g.mode==1 and server.raid.deadline<=now:
            server.raid=Raid(deadline=now+150)
        return server.account(g)
    if g.job: return ["busy"]
    if op=="vehicle" and 0<=item<len(PRICE):
        cost=0 if g.owned & (1<<item) else PRICE[item]
        if cost>g.coins: return ["funds"]
        g.coins-=cost
        g.owned|=1<<item
        g.vehicle=item
    elif op=="tune" and 0<=item<len(MODS):
        if g.tuning & (1<<item): return server.account(g)
        if g.coins<MODS[item]: return ["funds"]
        g.coins-=MODS[item]
        g.tuning|=1<<item
    else: return ["busy"]
    server.store.persist(g)
    return server.account(g)


def chase(g, now, dt):
    x,_,z=g.position
    if not g.patrol:
        g.patrol=[x,z+10 if z<-8 else z-10]
    # The interceptor advances through the actual road positions left by the driver.
    if not g.trail or math.dist(g.trail[-1],[x,z])>1.2:
        g.trail.append([x,z])
    budget=(3.6 if g.job==2 else 4.25)*dt
    while g.trail and budget>0:
        point=g.trail[0]
        distance=math.dist(point,g.patrol)
        if distance<=budget:
            budget-=distance
            g.patrol=g.trail.pop(0)
        else:
            g.patrol=[v+(end-v)*budget/distance for v,end in zip(g.patrol,point)]
            break
    if len(g.trail)>128: g.trail=g.trail[-128:]
    if math.dist(g.patrol,[x,z])<2.1: g.pursuit+=dt
    else: g.pursuit=max(0.,g.pursuit-dt)
    return g.pursuit>(2.8 if g.tuning & 4 else 1.65)


def contract(server,g,now,dt):
    raid=server.raid
    together=g.mode==1 and g.job==3
    x,_,z=g.position
    if (together and now>=raid.deadline) or now-g.started>150 or (g.heat and chase(g,now,dt)):
        raid.members.discard(g.number)
        g.loss+=1
        reset(g)
        return
    if g.foot: return
    sites=POINTS[g.job]
    for i,point in enumerate(sites):
        mask=raid.mask if together else g.seals
        if mask & (1<<i) or math.dist((x,z),point)>2: continue
        if together:
            raid.members.add(g.number)
            raid.mask|=1<<i
        g.seals|=1<<i
        if g.job>=2 and not g.heat:
            g.heat=g.job
            g.trail=[]
    mask=raid.mask if together else g.seals
    if mask!=(1<<len(sites))-1 or math.hypot(x,z)>=2 or (together and g.number not in raid.members): return
    payees=[g]
    if together:
        payees=[p for p in server.crew() if p.job==3 and (p.number in raid.members or p.riding in raid.members)]
        if not payees: return
    amount=PRIZE[g.job]//len(payees)
    for p in payees:
        p.coins+=amount
        p.contracts+=1
        p.missions|=1<<(g.job-1)
        p.wins+=1
        p.latest_delivery=7+g.job
    with server.store.db:
        for p in payees: server.store.persist(p,False)
    if together:
        for p in server.crew():
            if p.job==3: reset(p)
        server.raid=Raid()
    else: reset(g)
