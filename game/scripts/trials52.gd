extends RefCounted
# Compact interactive exhibits. Each station is played in calibrated reach.
# Only goal changes are persistent. No timing data enters the legacy leaderboards.
const TITLES=[
"Przekaźnik|Relay keeper","Korona|Canopy","Korzeń fali|Root surge","Nocne zbiory|Midnight harvest","Strażnik sadu|Orchard guardian","Stara szklarnia|Glasshouse",
"Balast|Ballast","Suwnica|Gantry","Prądy|Updraft","Przemyt światła|Stolen light","Takielunek|Rigging","Słup światła|Light tower",
"Ślad burzy|Storm imprint","Regał|Bookcase","Płomień|Ember","Czytelnia ciszy|Silent stacks","Uziemienie|Ground wire","Korytarz|Corridor",
"Wybicie godziny|Chimes","Bezruch|Stillness","Sortownia|Sorting office","Karillon|Carillon","Otwarta koperta|Watch case","Zjazd|Chute",
"Nurkowanie|Dive","Podwójne echo|Double echo","Obrona promu|Ferry guard","Świetliki|Fireflies","Dwie smugi|Twin lights","Śluza|Floodgate",
"Po siedmiu sekundach|Seven seconds later","Świadkowie|Witnesses","Fałszywy rekwizyt|Wrong prop","Odważniki|Balances","Ostatnia piątka|Final high five","Most w szybie|Mirror bridge",
"Impuls|Impulse","Depozyt|Deposit","Ciche serca|Quiet hearts","Pułapka budowniczego|Builder’s trap","Cień|Shadow","Sobowtór|Doppelgänger","Lotki|Kites","Przewodnik|Conductor","Poprzednie okrążenie|Last lap","Bramkarz|Keeper","Pracownia|Workshop","Snop|Beam","Drabina|Ladder","Kreślarz|Sketch","Dyski|Discs","Pęknięcie|Fracture","Polowanie|Hunt",
"Kurtyna z soli|Salt curtain","Negatyw|Negative","Głuchy sonar|Silent sonar"]
const BRIEF=[
"Lewo, potem prawo, zanim zniknie echo|Left then right before echo fades",
"Dotknij obu koron w dowolnej kolejności|Touch both crowns in any order",
"Chwyć rdzeń i uciekaj naprzemiennie|Grip the core then alternate to escape",
"Łap po stronie światła, oddaj do wozu po drugiej|Catch the lit side, pass across to cart",
"Trzy uderzenia i chwyt obu dłoni|Three taps then grip both hands",
"Posadź z lewej, odczekaj, zbierz z prawej|Plant left, wait, harvest right",
"Przesuń ciężar na świecącą burtę|Move ballast to the lit side",
"Lewo przesuwa dźwig, prawo opuszcza|Left moves crane, right drops",
"Rozłóż ręce, potem je zbliż. Powtórz|Spread hands then fold and repeat",
"Zabierz soczewkę, unikaj czerwieni|Take the lens and avoid red",
"Pociągnij w dół ręką ze światłem|Pull down with the lit hand",
"Naciśnij, kiedy snop rozjaśnia stopień|Grip while the step is lit",
"Zapamiętaj trzy błyski, powtórz po pauzie|Watch three flashes then repeat",
"Chwyć i rozsuń półki na boki|Grip and pull the shelves apart",
"Przenoś żar zanim zgaśnie|Pass the ember before it fades",
"Znajdź szept, przesuń tom, przytrzymaj hamulec|Find whisper, slide book, hold brake",
"Zwab błysk i zmień stronę przed uderzeniem|Lure lightning then switch before impact",
"Powtórz zmieniający się układ|Match the shifting corridor",
"Traf w podświetloną godzinę przy dźwięku|Match the lit side on the chime",
"Zatrzymaj dłonie przed chwytem|Hold still before gripping",
"Sortuj wg lampy. W połowie odwróć strony|Sort by light. Reverse halfway",
"Powtórz trzy tony. Niski to lewa|Repeat three tones. Low means left",
"Włóż tryb w zielonym oknie|Insert gear during green window",
"Omijaj przeszkody po przeciwnej stronie|Dodge opposite the obstacle",
"Zagarniaj wodę oburącz w swoją stronę|Sweep both hands toward you",
"Złóż dłonie, potem szybko złap perłę|Clap then quickly grab the pearl",
"Odganiaj ryby uderzeniem po stronie lampy|Repel fish by tapping the lit side",
"Przyciągnij rój nieruchomą dłonią|Attract the swarm with a steady hand",
"Prowadź dłonie na wskazane wysokości|Match both hands to the light heights",
"Podnieś wodę z lewej, otwórz z prawej|Raise water left then open right",
"Nagraj lewą, odpowiedz prawą po 7 s|Record left, answer right after 7 s",
"Patrz na świadka i dotknij drugiej strony|Look at witness and touch opposite side",
"Znajdź stronę z przekrzywioną maską|Choose the tilted mask",
"Wybierz cięższy, niżej zawieszony odważnik|Choose the lower, heavier weight",
"Złap uciekające światło, na końcu obie dłonie|Catch the light, finish with both hands",
"Odczytaj światło w odbiciu i odwróć stronę|Mirror the light to cross",
"Trafiaj w światło, nie w czerwień|Hit the light and avoid red",
"Przenoś ładunek z lewej do prawej|Transfer cargo left to right",
"Zdejmuj dzwony powoli|Lift bells slowly",
"Zbuduj 3 przeszkody i omiń je|Build three obstacles then dodge them",
"Złap światło zanim przejmie je cień|Grab the light before the shadow",
"Złap maskę, która zmieniła rytm|Catch the mask that changed rhythm",
"Zrywaj latawce. Złoty daje 3|Snatch kites. Gold scores three",
"Unikaj czerwonej strony|Avoid the red side",
"Nagraj 3 ruchy i dogoń własne echo|Record three moves then match the echo",
"Chwyć po stronie światła i rzuć w przeciwną|Catch the light and throw across",
"Lewa część, prawa część, obie na raz|Left part, right part, both together",
"Kryj się po ciemnej stronie|Hide on the dark side",
"Ciągnij na zmianę w dół|Pull down alternating hands",
"Chwyt rysuje. Połącz świecące punkty|Grip to draw. Join the glowing dots",
"Wypuszczaj dysk w stronę światła|Release the disc toward the light",
"Pomiń pęknięty dzwon. Buduj serię|Skip broken bells and build a streak",
"Trzy totemy, potem brama|Three totems then the gate",
"Ściągaj linki, zablokuj obiema dłońmi|Pull the cords and lock with both hands",
"Obejmij światło dłońmi, puść oba chwyty|Frame light with both hands then release",
"Włącz sonar z lewej, ucisz z prawej|Start sonar left, silence it right"]
const GOALS=[3,2,7,10,4,3,7,2,5,4,15,6,3,3,5,3,4,6,7,5,8,3,8,9,6,4,9,4,5,6,3,3,9,3,5,7,12,6,6,3,8,5,14,7,3,5,6,6,10,6,7,12,4,9,4,3]
var id:int
var goal:int
var score:=0
var lives:=3
var time:=60.
var elapsed:=0.
var age:=0.
var stage:=0
var pattern:=[]
var side:=0
var lit:=true
var previous:=[false,false]
var prev_pos:=[]
var origin:=[]
var calm:=0.
var hold:=0.
var seed52:=0
var done:=false
var lost:=false
var scratch:=0
var last_beat:=-1
var moved:=0.
var phase:=0.
var bonus:=0
var order:=0
var caption:=""
var sound:=-1

func _init(index:int,key:int):
	id=index
	seed52=key%4096
	goal=GOALS[id]
	lives=5 if id in [15,30] else 3
	time=120. if id==52 else (90. if id in [15,30] else 60.)
	pattern=[seed52%2,1-(seed52%2),(seed52/2)%2]
	next_target()

func next_target():
	side=(seed52+score+score/3+id)%2
	if id in [0,5,29,30,37,55]: side=stage
	if id==13: side=2
	if id in [2,14,48]: side=score%2
	if id in [12,21] and score<3: side=pattern[score]
	if id in [39,44] and pattern.size()>=6 and score<3: side=pattern[3+score]^int(id==39)
	if id in [3,45] and stage: side=1-side
	if id in [4,34,46,53]: side=2 if score%3==2 and id in [46,53] or score==goal-1 else score%2

func win(n:=1):
	score=mini(goal,score+n)
	age=0.
	hold=0.
	stage=0
	lit=true
	sound=2
	done=score>=goal
	next_target()

func miss():
	if lost or done: return
	lives-=1
	age=0.
	hold=0.
	stage=0
	sound=4
	lost=lives<=0
	if id in [14,51]: score=0
	next_target()

func freeze():
	if id in [13,15]: stage=0
	previous=[true,true]
	prev_pos=[]
	origin=[]
	calm=0.
	hold=0.
	moved=0.

func step(dt:float,p:Array,g:Array,look:float,assist:bool):
	if done or lost: return
	elapsed+=dt
	age+=dt
	time=maxf(0.,time-dt)
	if time<=0.:
		lost=true
		return
	sound=-1
	phase=fmod(elapsed,2.)
	var held=[g[0]>.56,g[1]>.56]
	if prev_pos.is_empty():
		prev_pos=p.duplicate()
		origin=p.duplicate()
	var speed=maxf(p[0].distance_to(prev_pos[0]),p[1].distance_to(prev_pos[1]))/maxf(.001,dt)
	calm=calm+dt if speed<.28 else 0.
	var hit=-1
	var released=-1
	for k in 2:
		if held[k] and not previous[k]:
			hit=k
			origin[k]=p[k]
		if previous[k] and not held[k]: released=k
	previous=held
	prev_pos=p.duplicate()
	var both=held[0] and held[1]
	if both and hit>=0 and side==2: hit=2
	var span:float=p[0].distance_to(p[1])
	var beat=floori(elapsed/1.45)
	var change=beat!=last_beat
	last_beat=beat
	lit=true
	caption=""
	match id:
		0,5,30,37,55:
			var wait=7. if id==30 else (1.4 if id==5 else 0.)
			var limit=wait+2.6 if id!=55 else 1.65
			if stage:
				lit=age>=wait
				caption="%.1f"%maxf(0.,wait-age) if not lit else "→"
				if age>limit: miss()
				elif hit==1 and lit: win()
				elif hit>=0: miss()
			elif hit==0:
				stage=1
				age=0.
				side=1
				sound=1
		1:
			if hit>=0 and not scratch&(1<<hit):
				scratch|=1<<hit
				win()
				side=1-hit
		2,10,48,53:
			if side==2:
				if both: win()
			elif assist and hit==side: win()
			elif held[side] and origin[side].y-p[side].y>.13:
				origin[side]=p[side]
				win()
			elif not held[side]: origin[side]=p[side]
		3,45:
			if not stage and hit==side:
				stage=1
				side=1-side
				age=0.
			elif stage and age>3.: miss()
			elif stage and (hit==side or (released==1-side and absf(p[released].x)<.13)): win()
		4,34,46:
			if side==2:
				if both: win()
			elif hit>=0:
				if hit==side: win()
				else: miss()
		6:
			var x=(p[0].x+p[1].x)*.5
			hold=hold+dt if x*(side*2-1)>.105 or held[side] else 0.
			if hold>.6: win()
		7,29:
			var target=2+score%3
			caption="%d / %d"%[scratch,target]
			side=int(scratch==target)
			if hit==0: scratch=(scratch+1)%5
			if hit==1:
				if scratch==target: win()
				else: miss()
				scratch=0
		8,24:
			var open=span>.78 if id==8 else (p[0].z<-.5 and p[1].z<-.5)
			var close=span<.46 if id==8 else (p[0].z>-.32 and p[1].z>-.32)
			if assist: open=both; close=not held[0] and not held[1]
			if open: stage=1
			elif close and stage: win()
			side=2 if not stage else -1
		9,11,18,22,36,51:
			lit=phase>.68 and phase<1.78
			if hit>=0:
				if lit and side==hit:
					if id==51: bonus+=score
					win()
				else: miss()
		12,21:
			if elapsed<3.6:
				var slot=mini(2,int(elapsed/1.2))
				side=pattern[slot]
				lit=fmod(elapsed,1.2)<.84
				if scratch!=slot+1:
					scratch=slot+1
					sound=side*3
				caption="◉  %d / 3"%(slot+1)
			else:
				lit=false
				caption="▶"
				if hit>=0:
					if hit==pattern[score]: win()
					else: miss()
		13:
			if not held[0] and not held[1]: stage=0
			if stage==0 and both and hit==2:
				stage=1
				origin=p.duplicate()
			if stage==1 and both and (span-origin[0].distance_to(origin[1])>.21 or assist):
				win()
				stage=2 # Both grips must open before the next page.
		14:
			if age>3.5 and score>0: miss()
			elif hit>=0:
				if hit==side: win()
				else: miss()
		15:
			if stage==0:
				if int(age/1.6)!=scratch:
					sound=side*3
					scratch=int(age/1.6)
				if hit==side:
					stage=2 if assist else 1
					age=0.
				elif hit>=0: miss()
			elif stage==1:
				moved=absf(p[side].x-origin[side].x)
				caption="↔"
				if not held[side]: stage=0
				elif moved>.115 or assist:
					stage=2
					age=0.
					sound=3
			else:
				caption="◉  %.1f"%maxf(0.,1.-hold)
				hold=hold+dt if held[1-side] and (held[side] or age<3.) else 0.
				if hold>=1.: win()
				elif age>4.: miss()
		16:
			if not stage and hit==side:
				stage=1
				side=1-side
				age=0.
			elif stage:
				if hit==side: win()
				elif age>1.8: miss()
		17,23,35,43,47:
			if change: side=(beat+seed52+beat/3)%2
			if hit>=0:
				if hit==(side^int(id!=17)): win()
				else: miss()
		19,27,38:
			lit=calm>.55
			if id==27:
				if held[side] and calm>1.2: win(); calm=0.
			elif hit>=0:
				if hit==side and lit: win()
				else: miss()
		20:
			caption="↔" if score>=4 else ""
			if hit>=0:
				if hit==(side^int(score>=4)): win()
				else: miss()
		25:
			if stage==0 and (span<.18 or both):
				stage=1
				age=0.
				sound=3
			lit=stage>0
			if stage:
				if age>1.9: miss()
				elif span>.26 and hit==side: win()
		26,40,41,42:
			if age>2.75: miss()
			elif hit>=0:
				if hit==side: win(3 if id==42 and score%4==0 else 1)
				else: miss()
		28:
			var ok=(p[side].y>1.32 and p[1-side].y<1.12) or (assist and held[side])
			hold=hold+dt if ok else 0.
			if hold>.52: win()
		31:
			lit=look*(side*2-1)>.1 or assist
			if hit>=0:
				if lit and hit!=side: win()
				else: miss()
		32,33:
			if hit>=0:
				if hit==side: win()
				else: miss()
		39,44:
			if pattern.size()<6:
				caption="●  %d / 3"%(pattern.size()-3)
				if hit>=0:
					pattern.append(hit)
					next_target()
			elif hit>=0:
				if hit==side: win()
				else: miss()
		49:
			if held[side] and (assist and hit==side or p[side].distance_to(Vector3((side*2-1)*.23,1.19,-.4))<.16 and age>.32): win()
		50:
			if released>=0:
				if released==side:
					time+=1.2
					win()
				else: miss()
		52:
			if age>6.: miss()
			elif hit>=0:
				if hit==side: win()
				else: miss()
		54:
			if both and span>.34: stage=1
			if stage and not held[0] and not held[1]:
				sound=5
				win()
