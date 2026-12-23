"""A private room can host one opt-in harbour race alongside its other jobs."""
import math


class Convoy:
    def __init__(self):
        self.teams = {}
        self.score = [0, 0]
        self.deadline = 0.
        self.started = False

    def remove(self, g):
        self.teams.pop(g.number, None)
        if not self.teams:
            self.clear()

    def clear(self):
        self.teams.clear()
        self.deadline = 0.
        self.score = [0, 0]
        self.started = False

    def join(self, g, now):
        if not self.teams:
            self.deadline = now+45
        counts = list(self.teams.values())
        self.teams[g.number] = int(counts.count(0) > counts.count(1))
        if not self.started and len(self.teams)>=2:
            self.started = True
            self.deadline = now+90

    def update(self, station, now):
        if not self.teams: return
        if now < self.deadline and max(self.score)<6: return
        from harbor import reset
        with station.store.db:
            for number,team in self.teams.items():
                g = station.guests.get(number)
                if not g or g.job!=6: continue
                g.last_score = [team,*self.score]
                if g.delivered and self.score[team] >= self.score[1-team]:
                    g.coins += 700 if self.score[team] > self.score[1-team] else 350
                    g.wins += 1
                    g.contracts += 1
                    g.missions |= 32
                    g.latest_delivery = 13
                    station.store.persist(g,False)
                else:
                    g.loss += 1
                reset(g)
        self.clear()

    def drive(self, station, g, now, sites):
        self.update(station, now)
        if not self.started or g.foot or g.number not in self.teams: return
        team = self.teams[g.number]
        x,_,z=g.position
        if not g.seals:
            for i,point in enumerate(sites):
                if math.dist((x,z),point)<2:
                    g.seals=1<<i
                    break
        elif math.hypot(x,z)<2 and g.mileage>=16:
            points = g.seals.bit_length()
            self.score[team] += points
            g.delivered += points
            g.seals = 0
            g.mileage = 0
            self.update(station, now)
