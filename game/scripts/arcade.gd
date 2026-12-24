extends RefCounted

# A physical left and right strike, or a pause. No microphone or colour matching.
const CARDS := [
	["Sztafeta przez czas","Time relay","Nagraj 4 gesty. W powtórce uderzaj przeciwną dłonią.","Record 4 taps. Answer the replay with the opposite hand."],
	["Głuchy dyrygent","Silent conductor","Zapamiętaj serię i powtórz ją po sygnale.","Remember the pattern. Repeat it after the cue."],
	["Czyja to ręka?","Whose hand?","Wskaż stronę, po której ruch zmienił się w odbiciu.","Pick the side that changed in the reflection."],
	["Trumna na wynajem","Coffin carriers","Prostuj kufer. Uderz po wyższej stronie.","Level the coffin. Tap the higher side."],
	["Szept w rurach","Pipe whisper","Lewa obraca zawór. Prawa puszcza parę pod strzałką.","Left turns the valve. Right releases steam at the arrow."],
	["Pożyczone plecy","Behind you","Znak jest na plecach. Odpowiadaj jak w lustrze.","The sign faces away. Mirror the arrow."],
	["Krawcy przepaści","Gap stitchers","Wybierz krótszą nić. Oszczędź szpulę.","Choose the shorter thread. Save the spool."],
	["Nie karm podłogi","Don't feed the floor","Odbij paczkę przed upadkiem. Zmieniaj rękę.","Keep it up. Alternate hands before it falls."],
	["Nocna zmiana","Night shift","Spokojne paczki w lewo. Oddychające w prawo.","Still parcels left. Breathing parcels right."],
	["Kradzież cienia","Shadow theft","Przybij cień. Pomiń stronę światła.","Pin the shadow opposite the moving light."],
	["Seans przerwany","Broken reel","Wybierz wcześniejszą klatkę filmu.","Choose the earlier film frame."],
	["Kto zatrzymał windę?","Stuck lift","Lewa w dół, prawa w górę. Dojedź na wskazane piętro.","Left down, right up. Reach the requested floor."],
	["Czerwona nić","Red thread","Odtwórz drogę od końca i odwróć kierunki.","Retrace the path in reverse and swap directions."],
	["Pchli targ klątw","Cursed market","Lewa pomija, prawa kupuje. Bierz tylko całe maski.","Left passes, right buys. Take only intact masks."],
	["Konstruktor koszmarów","Nightmare builder","Ułóż 5 przeszkód. Omiń każdą drugą stroną.","Place 5 barriers. Dodge each on the opposite side."],
	["Pogrzeb orkiestry","Orchestra burial","Lewa gra, prawa kończy. Ucieknij z 5 nutami przed alarmem.","Left plays, right banks. Escape with 5 notes before the alarm."]]
const ARROWS := ["←","→"]
var kind := 0
var age := 0.0
var beat := 0.0
var hits := 0
var missed := 0
var target := 6
var closed := false
var victory := false
var tape := []
var order := []
var answer := 0
var phase := 0
var credit:=3
var cost:=1
var frames:=[]
var a := 0
var b := 0
var cue := ""
var accepted := -1.0
var pulse := -1
var rng := RandomNumberGenerator.new()

func _init(id: int, n: int):
	kind=id
	rng.seed=n
	if id==1: target=5
	if id==7: target=12
	if id in [0,14]: target=4 if id==0 else 5
	if id==15: target=5
	for i in 6: order.append(rng.randi_range(0,1))
	prepare()

func prepare():
	beat = 0.0
	a = rng.randi_range(1,8)
	b = (a+rng.randi_range(1,7)-1)%8+1
	answer = rng.randi_range(0,1)
	match kind:
		0,14:
			if phase==0: cue = "●   ".repeat(tape.size())+"?"
			elif kind==14:
				answer=1-tape[hits][1]
				cue="▣     ·" if answer==1 else "·     ▣"
			else: cue="…"
		1: cue = "   ".join(order.slice(0,target).map(func(side): return ARROWS[side]))
		2: cue = "●   ◆     /     "+("■   ◆" if answer==0 else "●   ■")
		3:
			a = rng.randi_range(1,3)*(1 if answer==1 else -1)
			b = 0
		4:
			a = (a%3)+1
			b = 0
		5: cue = ARROWS[1-answer]
		6:
			answer = int(a>b)
			cue = "—".repeat(a)+"    |    "+"—".repeat(b)
		7: answer = hits%2
		8: cue = "▣"
		10:
			# Restore a film strip in order. Only the two exposed ends are playable.
			if frames.is_empty():
				for i in range(target,0,-1):
					if rng.randi_range(0,1): frames.append(i)
					else: frames.push_front(i)
			answer=int(frames.front()>frames.back())
			cue="◀ "+str(frames.front())+"    ▶ "+str(frames.back())+"    / "+str(hits+1)
		11: answer = int(a<b)
		12:
			answer = 1-order[order.size()-hits-1]
			cue = "   ".join(order.map(func(side): return ARROWS[side]))
		13:
			cost=rng.randi_range(1,3)
			var intact:=answer==1
			answer=int(intact and credit>=cost)
			cue=("◆" if intact else "◈")+" $%d   /   $%d"%[cost,credit]
		15: cue = "♪ ".repeat(hits)
	update_text()

func update_text():
	match kind:
		3: cue = "%d    •    %d"%[4-a,4+a]
		4: cue = "%s     /     %s"%[["↑","→","↓","←"][b],["↑","→","↓","←"][a]]
		7: cue = ARROWS[answer]+"    "+"● ".repeat(maxi(0,ceili(4-beat*2)))
		8: cue = "‹   ▣   ›" if answer==1 and fmod(beat,.8)>.35 else "▣"
		9:
			answer = int(fmod(beat,2.4)>1.2)
			cue = "☀       ■" if answer else "■       ☀"
		11: cue = "%d    →    %d"%[a,b]
		15: cue = "♪ ".repeat(hits)+"     "+str(maxi(0,ceili(7-age)))+" s"

func fail():
	missed+=1
	if missed>=3 or kind in [0,15]: closed=true
	elif kind==7: beat=0

func score():
	hits+=1
	if hits>=target:
		victory=true
		closed=true
	else: prepare()

func tick(dt: float):
	if closed: return
	age+=dt
	beat+=dt
	if age>=60 or (kind==15 and age>=7):
		closed=true
		return
	if kind==0:
		if phase==0 and age>12: closed=true
		elif phase==1:
			var moment: float = tape[hits][0]+1.0
			if beat>moment+.52: fail()
			elif beat>=moment-.40:
				pulse = int(tape[hits][1])
				answer = 1-pulse
				cue=ARROWS[pulse]
	if kind==1 and phase==0 and beat>=3:
		phase=1
		cue="?"
	if kind==7 and beat>2: fail()
	if kind==9 and beat>2.4:
		fail()
		if not closed: prepare()
	update_text()

func tap(side: int) -> bool:
	if closed or side not in [0,1] or age-accepted<.15: return false
	if kind==1 and phase==0: return false
	accepted=age
	if kind in [0,14] and phase==0:
		if kind==0 and not tape.is_empty() and age-tape.back()[0]<.67: return false
		tape.append([age,side])
		if tape.size()==target: phase=1
		prepare()
		return true
	if kind==0:
		if pulse==-1: return false
		if side!=answer:
			fail()
			return false
		pulse=-1
		hits+=1
		cue="…"
		if hits==target:
			closed=true
			victory=true
		return true
	if kind==1:
		if side!=order[hits]:
			fail()
			hits=0
			phase=0
			prepare()
			return false
		hits+=1
		cue="● ".repeat(hits)+"?"
		if hits==target:
			closed=true
			victory=true
		return true
	if kind==3:
		a+=1 if side==0 else -1
		if absi(a)>4:
			fail()
			prepare()
			return false
		if a==0: score()
		else: update_text()
		return true
	if kind==4:
		if side==0:
			b=(b+1)%4
			update_text()
			return true
		if b!=a:
			fail()
			return false
		score()
		return true
	if kind==8 and beat<.4: return false
	if kind==10:
		if (frames.front() if not side else frames.back())!=hits+1:
			fail()
			return false
		if side: frames.pop_back()
		else: frames.pop_front()
		score()
		return true
	if kind==13:
		if side!=answer:
			fail()
			return false
		credit=credit-cost if side else mini(5,credit+1)
		score()
		return true
	if kind==11:
		a+=1 if side else -1
		if a==b: score()
		elif a<1 or a>8:
			fail()
			prepare()
			return false
		else: update_text()
		return true
	if kind==15:
		if side:
			closed=true
			victory=hits>=5
			return victory
		if beat<.60: return false
		hits+=1
		beat=0
		return true
	if side!=answer:
		fail()
		return false
	score()
	return true
