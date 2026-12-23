"""Contract rules for the private room. Only the server grants money."""
import math
import secrets
from dataclasses import dataclass, field

PRICE = (0, 180, 310, 460, 580, 820, 240, 650)
MODS = (125, 180, 240)
LIMIT = (9., 11., 8.6, 8., 7.6, 7., 11.6, 8.2)
POINTS = {1: ((-24,-12),), 2: ((24,-24), (12,-48)), 3: ((-24,-36),(24,-48),(0,-60)),
          4: ((-24,-24),(0,-48),(24,-24)),
          5: ((-24,-12),(0,-24),(24,-12)),
          6: ((0,-12),(-12,-24),(12,-36)),
          7: ((-48,-24),(0,-84),(48,-24))}
PRIZE = (0, 190, 450, 1200, 900, 520, 700, 1800)
HOLD = (1., 1.8, 1.2)
SHARED = (3,4,7)

def shared_job(server,job):
    return server.vault if job==7 else (server.storm if job==4 else server.raid)


SIGNALS=((-330,-402),(-6,-390),(318,-402),(-294,-186),(6,-210),
         (294,-186),(-294,18),(42,-6),(318,18))


HOUSES=SIGNALS+tuple((x+12,z) for x,z in SIGNALS)

def basin(x,z):
    return abs(x)<=30 and -65<=z< -29


def accessible(x,z,walking):
    if abs(x)>360 or not -432<=z<=48: return False
    if abs((x+6)%12-6)<=3.61 or abs((z+6)%12-6)<=3.61: return True
    if not walking: return False
    for px,pz in HOUSES:
        if abs(x-px)<=1.80 and abs(z-pz)<=1.80: return True
        if abs(x-px)<=.66 and 1.59<=z-pz<=3.11: return True
    return False


def duration(job):
    return 90 if job in (4,6) else 150


def detach(server,g):
    server.convoy.remove(g)
    for job in SHARED:
        raid=shared_job(server,job)
        raid.members.discard(g.number)
        if g.job==job and g.mode==1 and not any(p is not g and p.job==job for p in server.crew()):
            raid.mask=0
            raid.deadline=0
            raid.members.clear()
        elif g.job==job and g.mode==1 and not raid.members and raid.mask:
            # Nobody left who can deliver the loot. Reopen the last checkpoint.
            raid.mask &= ~(1 << (raid.mask.bit_length()-1))


@dataclass
class Raid:
    mask: int = 0
    members: set = field(default_factory=set)
    deadline: float = 0


def reset(g):
    g.job = g.seals = g.delivered = 0
    g.real=-1
    g.pursuit = g.heat = 0.
    g.trail=[]
    g.hold=g.escape=0.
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
        detach(server,g)
        g.foot=False
        g.freight=g.mileage=0
        g.position=[0,0,0]
        reset(g)
        return ["home"]
    if len(args)!=1 or type(args[0]) is not int or not garage(g): return ["busy"]
    item=args[0]
    if op=="mission" and 0<=item<=7:
        if item in (6,7) and any(p.riding==g.number for p in server.guests.values()): return ["busy"]
        if item and item==g.job: return server.account(g)
        if g.job: detach(server,g)
        reset(g)
        g.mileage=0
        g.last_score=[]
        g.started=now
        g.job=item
        if item in SHARED and g.mode==1:
            raid=shared_job(server,item)
            if raid.deadline<=now:
                raid.mask=0
                raid.members.clear()
                raid.deadline=now+duration(item)
        if item==5: g.real=secrets.randbelow(3)
        if item==6:
            server.convoy.update(server,now)
            server.convoy.join(g,now)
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
    distance_to_driver=math.dist(g.patrol,[x,z])
    g.escape=g.escape+dt if distance_to_driver>24 else 0.
    if g.escape>=4:
        g.heat=g.pursuit=g.escape=0.
        g.trail.clear()
        g.patrol=[]
        return False
    budget=(3.6 if g.job==2 else 4.25)*dt*(1.2 if distance_to_driver>14 else 1.)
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
    if g.job==6:
        server.convoy.drive(server,g,now,POINTS[6])
        return
    job=g.job
    raid=shared_job(server,job)
    together=g.mode==1 and job in SHARED
    x,_,z=g.position
    if (together and now>=raid.deadline) or now-g.started>duration(job) or (g.heat and chase(g,now,dt)):
        detach(server,g)
        g.loss+=1
        reset(g)
        return
    if g.foot:
        g.hold=0.
        return
    sites=POINTS[g.job]
    if job==7:
        mask=raid.mask if together else g.seals
        stage=mask.bit_count()
        if stage<3:
            if math.dist((x,z),sites[stage])>=2 or g.speed>=.48:
                g.hold=0.
                return
            g.hold+=dt
            if g.hold+1e-6<HOLD[stage]: return
            g.hold=0.
            g.seals|=1<<stage
            if together:
                raid.members.add(g.number)
                raid.mask|=1<<stage
            for driver in (server.crew() if together else [g]):
                if driver.job!=7: continue
                driver.hold=driver.escape=0.
                if stage==1:
                    driver.heat=7
                    driver.trail=[]
                    driver.patrol=[]
                elif stage==2:
                    driver.heat=driver.pursuit=0.
                    driver.patrol=[]
                    driver.trail=[]
            return
    for i,point in enumerate(sites):
        mask=raid.mask if together else g.seals
        if mask & (1<<i) or math.dist((x,z),point)>2: continue
        if job==5:
            if g.seals: continue
            if i!=g.real:
                g.heat=5
                continue
            g.seals=7
            g.heat=0
            g.patrol=[]
            break
        if together:
            raid.members.add(g.number)
            raid.mask|=1<<i
        g.seals|=1<<i
        if g.job in (2,3) and not g.heat:
            g.heat=g.job
            g.trail=[]
    mask=raid.mask if together else g.seals
    if mask!=(1<<len(sites))-1 or math.hypot(x,z)>=2 or (together and g.number not in raid.members): return
    payees=[g]
    if together:
        payees=[p for p in server.crew() if p.job==job and (p.number in raid.members or p.riding in raid.members)]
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
            if p.job==job: reset(p)
        if job==7: server.vault=Raid()
        elif job==4: server.storm=Raid()
        else: server.raid=Raid()
    else: reset(g)
