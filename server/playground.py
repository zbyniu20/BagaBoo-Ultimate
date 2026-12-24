"""Private-room social arenas. No client-supplied scores or free-form messages."""
import math
from blackout import floor, distance, PADS

HIDE, PLAGUE, TURF, BUILD, BALL, BEACON, RELAY = range(39,46)
ZONES=range(HIDE,RELAY+1)


def cell(n):
    return [n%20-9.5,0,n//20-17.5]


def clears_tile(p, n):
    x, _, z = cell(n)
    dx = max(0, abs(p[0]-x)-.48)
    dz = max(0, abs(p[2]-z)-.48)
    return dx*dx + dz*dz >= .0576


class Arena:
    def __init__(self,zone):
        self.zone=zone
        self.serial=0
        self.tiles={}
        self.rev=0
        self.last=0.
        self.reset()

    def reset(self):
        self.phase=0
        self.until=0.
        self.release=0.
        self.groups={}
        self.tagged=set()
        self.scores=[0.,0.]
        self.winner=-1
        self.pad=0
        self.ball=[0.,-8.,0.,0.]
        self.kick=0.
        self.next_tag=0.

    def clear(self,p):
        if self.zone!=BUILD: return floor(p[0],p[2]) if self.zone<BALL else abs(p[0])<11 and -19<p[2]<3
        return abs(p[0])<9.95 and -17.95<p[2]<1.95 and all(clears_tile(p,n) for n in self.tiles)

    def locked(self,g,now):
        return self.zone==HIDE and self.phase==2 and (g.number in self.tagged or
                (self.groups.get(g.number)==0 and now<self.release))

    def accept(self,g,p,now):
        if not self.clear(p): return False
        if g.zone!=self.zone: return distance(p,[0,0,0])<=.9
        d=distance(p,g.position)
        if self.locked(g,now): return d<=.025
        if d>4.5*min(1,max(0,now-g.seen))+.32: return False
        for i in range(1,math.ceil(d/.22)):
            f=i*.22/d
            if not self.clear([a+(b-a)*f for a,b in zip(g.position,p)]): return False
        return True

    def action(self,g,args,players,now):
        if g.hidden or not g.pose or now-g.seen>.55: return
        if self.zone==BUILD and len(args)==2 and all(type(i) is int for i in args):
            index,rev=args
            if rev!=self.rev or not 0<=index<400: return
            at=cell(index)
            if distance(at,g.position)>2.65: return
            current=self.tiles.get(index,0)
            if current==3:
                del self.tiles[index]
            else:
                if not current and len(self.tiles)>=80: return
                if distance(at,[0,0,0])<1.6 or any(distance(at,p.position)<.86 for p in players.values() if p.zone==BUILD): return
                self.tiles[index]=current+1
            self.rev+=1
        elif self.zone==BALL and not args and self.phase==2 and now>=self.kick and g.number in self.groups:
            x,z=self.ball[:2]
            if math.hypot(g.position[0]-x,g.position[2]-z)>2.: return
            yaw=g.pose[-1]
            self.ball[2:]=[-10.*math.sin(yaw),-10.*math.cos(yaw)]
            self.kick=now+.26

    def finish(self,winner,now):
        self.phase=3
        self.winner=winner
        self.until=now+5.

    def update(self,players,now):
        dt=min(.2,max(0.,now-self.last))
        self.last=now
        if self.zone==BUILD: return
        online={p.number:p for p in players.values() if p.active and not p.hidden and p.zone==self.zone and p.pose and now-p.seen<1.6}
        if self.phase==3:
            if now>=self.until: self.reset()
            return
        if len(online)<2:
            if self.phase: self.reset()
            return
        if self.phase==0:
            self.phase,self.until=1,now+5.
            return
        if self.phase==1:
            if now<self.until: return
            ids=sorted(online)
            k=self.serial%len(ids)
            self.serial+=1
            for i,n in enumerate(ids[k:]+ids[:k]):
                self.groups[n]=int(i>0) if self.zone in (HIDE,PLAGUE) else i%2
            self.phase=2
            self.until=now+90.
            self.release=now+{HIDE:12.,PLAGUE:6.}.get(self.zone,0.)
            return
        for n in set(self.groups)-set(online):
            del self.groups[n]
            self.tagged.discard(n)
        if len(set(self.groups.values()))<2:
            self.reset()
            return
        active={i:p.position for i,p in online.items() if i in self.groups and now-p.seen<.5}
        if self.zone in (HIDE,PLAGUE):
            if now>=self.until: return self.finish(1,now)
            if now<max(self.release,self.next_tag): return
            for i in active:
                if self.groups[i]!=1 or i in self.tagged: continue
                if any(self.groups[j]==0 and distance(active[i],active[j])<1.08 for j in active):
                    if self.zone==PLAGUE: self.groups[i]=0
                    else: self.tagged.add(i)
                    self.next_tag=now+1.15
                    break
            if not any(t==1 and i not in self.tagged for i,t in self.groups.items()): self.finish(0,now)
            return
        if self.zone==BEACON:
            t=now-self.release
            self.ball[:2]=[6*math.sin(t*.34),-8+6*math.cos(t*.34)]
            sides={self.groups[i] for i,pos in active.items() if distance(pos,[self.ball[0],0,self.ball[1]])<1.6}
            if len(sides)==1: self.scores[sides.pop()]+=dt
        elif self.zone==RELAY:
            sides={self.groups[i] for i,pos in active.items() if distance(pos,[self.ball[0],0,self.ball[1]])<1.15}
            if len(sides)==1:
                self.scores[sides.pop()]+=1
                self.ball[:2]=[(6,-14),(-6,-14),(-6,-2),(6,-2)][self.pad%4]
                self.pad+=1
        elif self.zone==TURF:
            self.pad=int((90-(self.until-now))/15)%3
            x,z=PADS[self.pad]
            sides={self.groups[i] for i,pos in active.items() if distance(pos,[x,0,z])<1.26}
            if len(sides)==1: self.scores[sides.pop()]+=dt
        else:
            x,z,vx,vz=self.ball
            for _ in range(4):
                x+=vx*dt*.25
                z+=vz*dt*.25
                if abs(x)>=10.65:
                    vx=-math.copysign(abs(vx),x)
                    x=max(-10.65,min(10.65,x))
                if abs(z+8)>=10.65:
                    if abs(x)<2.:
                        self.scores[int(z>0)]+=1
                        x,z,vx,vz=0.,-8.,0.,0.
                        self.kick=now+1.5
                        break
                    vz=-math.copysign(abs(vz),z+8)
                    z=max(-18.65,min(2.65,z))
            self.ball=[x,z,vx*math.exp(-.32*dt),vz*math.exp(-.32*dt)]
        if now>=self.until or max(self.scores)>=({BALL:3,RELAY:7}.get(self.zone,30)):
            self.finish(2 if self.scores[0]==self.scores[1] else int(self.scores[1]>self.scores[0]),now)

    def state(self,now):
        return [self.zone,self.phase,self.serial,max(0,math.ceil(self.until-now)),max(0,math.ceil(self.release-now)),
                self.groups,sorted(self.tagged),[round(x,1) for x in self.scores],self.winner,self.pad,
                [round(v,3) for v in self.ball[:2]],self.rev,self.tiles]
