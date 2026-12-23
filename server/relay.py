"""One opt-in arcade race at a time. Informal results carry no financial reward."""
import secrets
import time


class Relay:
    def __init__(self):
        self.round=0
        self.stop=0.
        self.start=0.
        self.members=set()
        self.scores={}
        self.kind=-1
        self.seed=0

    def leave(self,number):
        self.members.discard(number)
        self.scores.pop(number,None)
        if not self.members:
            self.stop=0.
        elif len(self.members)<2 and self.start>time.monotonic():
            self.start=0.

    def handle(self,g,args):
        if g.zone!=-1 or g.hidden or not args or any(type(v) is not int for v in args): return
        now=time.monotonic()
        if args==[-1]:
            self.leave(g.number)
            return ["left"]
        if len(args)==1 and 0<=args[0]<16:
            if now>=self.stop:
                self.members.clear()
                self.scores.clear()
                self.round+=1
                self.kind=args[0]
                self.seed=secrets.randbelow(2**30)
                self.start=0.
                self.stop=now+50
            if self.kind!=args[0] or (self.start and now>=self.start): return ["running"]
            self.members.add(g.number)
            if len(self.members)==2 and not self.start:
                self.start=now+6
                self.stop=self.start+75
            return ["registered",self.round]
        if len(args)==3 and args[0]==self.round and g.number in self.members and g.number not in self.scores:
            _,hits,won=args
            elapsed=now-self.start
            maximum={0:4,1:5,7:12,14:5,15:5}.get(self.kind,6)
            if self.start and .13*hits<=elapsed<=64 and 0<=hits<=maximum and won in (0,1) and (not won or hits==maximum):
                self.scores[g.number]=[g.number,won,hits,round(elapsed,2)]
                if len(self.scores)==len(self.members): self.stop=now+8
                return ["ranked"]

    def snapshot(self):
        now=time.monotonic()
        if now>=self.stop: return []
        rows=sorted(self.scores.values(),key=lambda s:(-s[1],-s[2],s[3],s[0]))
        return [self.round,self.kind,self.seed,round(self.start-now,2) if self.start else 99,
                sorted(self.members),rows,round(self.stop-now,2)]
