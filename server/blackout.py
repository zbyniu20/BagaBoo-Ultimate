"""One private station arena. Only recent server-accepted poses can score."""
import math

PADS=((-9,-3),(9,-9),(0,-18))
COLUMNS=((-5,-3),(5,-3),(-5,-13),(5,-13),(0,-8))
ZONE=38


def floor(x,z):
    return (-11<=x<=11 and -19<=z<=3 and
            all(abs(x-a)>=1.55 or abs(z-b)>=1.55 for a,b in COLUMNS))


def distance(p,q):
    return math.hypot(p[0]-q[0],p[2]-q[2])


class Blackout:
    def __init__(self):
        self.round=0
        self.reset()

    def reset(self):
        self.players=set()
        self.caught=set()
        self.safe={}
        self.phase=self.hunter=self.step=self.winner=0
        self.until=self.next_tag=self.progress=0.
        self.last=0.

    def accept(self,g,xyz,now):
        if not floor(xyz[0],xyz[2]): return False
        if g.zone!=ZONE: return distance(xyz,(0,0,0))<=.9 and g.number not in self.caught
        gap=min(1.,max(0.,now-g.seen))
        travel=distance(xyz,g.position)
        if g.number in self.caught: return travel<=.025
        if travel>4.2*gap+.38: return False
        for i in range(1,math.ceil(travel/.28)):
            f=i*.28/travel
            if not floor(g.position[0]+(xyz[0]-g.position[0])*f,
                         g.position[2]+(xyz[2]-g.position[2])*f): return False
        return True

    def finish(self,winner,now):
        self.phase,self.winner,self.until=3,winner,now+6.
        self.caught.clear()

    def update(self,guests,now):
        online={p.number:p for p in guests.values() if p.active and not p.hidden and p.zone==ZONE
                and p.pose and now-p.seen<1.6}
        dt=min(.2,max(0.,now-self.last))
        self.last=now
        if self.phase==3:
            if now>=self.until: self.reset()
            return
        if self.phase==0:
            if len(online)>=2:
                self.phase,self.until=1,now+7.
            return
        if len(online)<2:
            self.reset()
            return
        if self.phase==1:
            if now<self.until: return
            self.players=set(online)
            self.hunter=sorted(self.players)[self.round%len(self.players)]
            self.round+=1
            self.phase,self.until,self.next_tag=2,now+90.,now+5.
            return
        self.players.intersection_update(online)
        self.caught.intersection_update(self.players)
        if self.hunter not in self.players or len(self.players)<2:
            self.reset()
            return
        if now>=self.until:
            self.finish(1,now)
            return
        hunter=online[self.hunter]
        free=self.players-self.caught-{self.hunter}
        active={i for i in free if now-online[i].seen<.42}
        if now>=self.next_tag and now-hunter.seen<.42:
            near=[i for i in active if self.safe.get(i,0)<=now and distance(hunter.position,online[i].position)<1.02]
            if near:
                hit=min(near,key=lambda i:(distance(hunter.position,online[i].position),i))
                self.caught.add(hit)
                active.remove(hit)
                self.next_tag=now+1.4
        if len(self.caught)==len(self.players)-1:
            self.finish(1,now)
            return
        for i in sorted(self.caught):
            if (distance(hunter.position,online[i].position)>1.65 and
                    any(distance(online[q].position,online[i].position)<1.2 for q in active)):
                self.caught.remove(i)
                self.safe[i]=now+4.
        x,z=PADS[self.step]
        charging=any(distance(online[i].position,(x,0,z))<1.23 for i in active)
        self.progress=self.progress+dt if charging else 0.
        if self.progress>=.65:
            self.step+=1
            self.progress=0.
            if self.step==len(PADS): self.finish(2,now)

    def state(self,now):
        return [self.phase,self.round,self.hunter,self.step,sorted(self.caught),
                max(0,math.ceil(self.until-now)),self.winner,sorted(self.players),
                max(0,math.ceil(self.next_tag-now)),int(100*self.progress/.65)]
