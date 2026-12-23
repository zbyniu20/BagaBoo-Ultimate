"""One ten-second offer per inbox. Counters survive reconnects within a station."""
from dataclasses import dataclass

@dataclass(frozen=True)
class Offer:
    number: int
    sender: int
    target: int
    zone: int
    route: str
    expires: float
    pair: tuple
    attempt: int

class Invitations:
    def __init__(self):
        self.pending={}
        self.attempts={}
        self.retry={}
        self.outcomes={}
        self.sequence=0

    @staticmethod
    def key(player):
        return player.profile or -player.number

    def close(self,offer,reason):
        del self.pending[offer.target]
        if reason=="accepted" or (reason=="timeout" and offer.attempt>=3):
            self.attempts.pop(offer.pair,None)
            self.retry.pop(offer.pair,None)
        self.outcomes[offer.sender]=[offer.number,reason,offer.target,offer.attempt]

    def expire(self,players,now):
        for offer in list(self.pending.values()):
            src=players.get(offer.sender)
            dst=players.get(offer.target)
            if now>=offer.expires:
                self.close(offer,"timeout")
            elif (not src or not dst or not src.active or not dst.active or src.hidden or dst.hidden or src.quiet or dst.quiet
                    or (src.zone,src.route)!=(offer.zone,offer.route)
                    or src.number in dst.silenced or dst.number in src.silenced):
                self.close(offer,"cancelled")

    def send(self,players,src,args,now):
        self.expire(players,now)
        if len(args)!=2 or any(type(v) is not int for v in args): return
        dst=players.get(args[0])
        if (not dst or dst is src or src.hidden or dst.hidden or src.quiet or dst.quiet or not dst.active
                or src.zone!=args[1] or src.number in dst.silenced or dst.number in src.silenced
                or not src.pose or now-src.seen>2):
            return ["offer_error","unavailable"]
        if dst.number in self.pending or sum(src.number in (p.sender,p.target) for p in self.pending.values())>=3 or sum(dst.number in (p.sender,p.target) for p in self.pending.values())>=3:
            return ["offer_error","busy"]
        if 30<=src.zone<=36 and src.zone-30 not in dst.solved:
            return ["offer_error","locked"]
        pair=(self.key(src),self.key(dst))
        count=self.attempts.get(pair,0)
        if count>=3:
            if now<self.retry.get(pair,0): return ["offer_error","limit"]
            count=0
        self.retry[pair]=now+30
        self.sequence+=1
        self.attempts[pair]=count+1
        self.pending[dst.number]=Offer(self.sequence,src.number,dst.number,src.zone,src.route,now+10,pair,count+1)
        self.outcomes[src.number]=[self.sequence,"pending",dst.number,count+1]
        return ["offer_sent",dst.number,count+1]

    def answer(self,players,dst,args,now):
        self.expire(players,now)
        if len(args)!=2 or type(args[0]) is not int or type(args[1]) is not bool: return
        offer=self.pending.get(dst.number)
        if not offer or offer.number!=args[0]: return ["offer_error","expired"]
        if not args[1]:
            self.close(offer,"declined")
            return ["declined",offer.number]
        if 30<=offer.zone<=36 and offer.zone-30 not in dst.solved:
            self.close(offer,"cancelled")
            return ["offer_error","locked"]
        self.close(offer,"accepted")
        return ["join_level",offer.number,offer.zone,offer.route]

    def private(self,player,now):
        offer=self.pending.get(player.number)
        incoming=[] if not offer else [offer.number,offer.sender,offer.zone,
                   max(0,round(1000*(offer.expires-now))),offer.attempt]
        return [incoming,self.outcomes.get(player.number,[])]

    def leave(self,number):
        for offer in list(self.pending.values()):
            if number in (offer.sender,offer.target): self.close(offer,"cancelled")
        self.outcomes.pop(number,None)
        self.attempts={pair:n for pair,n in self.attempts.items() if -number not in pair}
        self.retry={pair:t for pair,t in self.retry.items() if -number not in pair}
