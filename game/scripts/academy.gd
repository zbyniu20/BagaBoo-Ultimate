extends RefCounted
const Lang=preload("res://scripts/locale_book.gd")
const Words=preload("res://scripts/crossing_words.gd")
const Shop=preload("res://scripts/atelier.gd")
const UI:=[
	"Training|Samouczek|Training|Práctica|Entraînement|Training|Allenamento|Treino",
	"Field guide|Poradnik|Handbuch|Guía|Guide|Handleiding|Guida|Guia",
	"Reminders|Podpowiedzi|Tipps|Pistas|Astuces|Tips|Suggerimenti|Dicas",
	"Skip|Pomiń|Überspringen|Omitir|Passer|Overslaan|Salta|Saltar",
	"Move forward|Rusz do przodu|Vorwärts|Avanza|Avance|Ga vooruit|Avanza|Avança",
	"Turn right|Obróć się w prawo|Nach rechts drehen|Gira a la derecha|Tourne à droite|Draai rechts|Gira a destra|Vira à direita",
	"Hold the left grip|Przytrzymaj lewy chwyt|Linken Griff halten|Sujeta el agarre izquierdo|Tiens la poignée gauche|Houd links vast|Tieni la presa sinistra|Segura o punho esquerdo",
	"Press the right trigger|Naciśnij prawy spust|Rechten Abzug drücken|Pulsa el gatillo derecho|Presse la gâchette droite|Druk de rechtertrekker in|Premi il grilletto destro|Prime o gatilho direito",
	"Left up, right down|Lewa w górę, prawa w dół|Links hoch, rechts runter|Izquierda arriba, derecha abajo|Gauche en haut, droite en bas|Links omhoog, rechts omlaag|Sinistra su, destra giù|Esquerda cima, direita baixo",
	"Raise both hands to chest height|Obie dłonie na wysokość klatki|Beide Hände auf Brusthöhe|Ambas manos al pecho|Les deux mains à la poitrine|Beide handen op borsthoogte|Mani al petto|Mãos ao peito",
	"Send a decoy on the trail|Na trasie odciągnij łowcę echem|Auf dem Pfad ablenken|Distrae en la ruta|Fais diversion en chemin|Leid de jager af|Distrai sul percorso|Distrai no caminho",
	"Ready for the station|Czas na stację|Bereit für die Station|A la estación|Prêt pour la gare|Naar het station|Pronti per la stazione|Vamos à estação",
	"Release the controls|Puść przyciski i gałki|Bedienelemente loslassen|Suelta los controles|Relâche les commandes|Laat alles los|Rilascia i comandi|Solta os controlos",
	"Practice here|Ćwicz na miejscu|Hier üben|Practica aquí|Entraîne-toi ici|Oefen hier|Prova qui|Pratica aqui",
	"Trails|Trasy|Wege|Rutas|Parcours|Routes|Percorsi|Percursos",
	"Trials|Próby|Aufgaben|Pruebas|Épreuves|Proeven|Prove|Provas",
	"Team|Drużyna|Team|Equipo|Équipe|Team|Squadra|Equipa",
	"Mechanics|Mechaniki|Spielregeln|Mecánicas|Mécaniques|Spelregels|Meccaniche|Mecânicas",
	"Next step|Następny krok|Nächster Schritt|Siguiente paso|Étape suivante|Volgende stap|Passo successivo|Próximo passo",
	"Left stick|Lewa gałka|Linker Stick|Palanca izquierda|Stick gauche|Linkerstick|Levetta sinistra|Manípulo esquerdo",
	"Right stick|Prawa gałka|Rechter Stick|Palanca derecha|Stick droit|Rechterstick|Levetta destra|Manípulo direito",
	"Raise your left wrist|Unieś lewy nadgarstek|Linkes Handgelenk anheben|Alza la muñeca izquierda|Lève le poignet gauche|Til je linkerpols op|Alza il polso sinistro|Ergue o pulso esquerdo",
	"Return to the bridge|Wróć na środek mostu|Zurück zur Brücke|Vuelve al puente|Retour au pont|Terug naar de brug|Torna al ponte|Volta à ponte",
	"Stop and release|Zatrzymaj się i puść|Anhalten und loslassen|Para y suelta|Arrête et relâche|Stop en laat los|Fermati e rilascia|Para e solta",
	"Approach the marker|Podejdź do znacznika|Zur Markierung|Acércate a la marca|Approche du repère|Ga naar de markering|Vai al segno|Vai à marca",
	"Touch, release and repeat|Dotknij, puść i powtórz|Berühren, loslassen, wiederholen|Toca, suelta y repite|Touche, relâche et répète|Raak aan, laat los en herhaal|Tocca, lascia e ripeti|Toca, solta e repete",
	"Practice again|Powtórz ćwiczenia|Erneut üben|Repetir práctica|Recommencer|Opnieuw oefenen|Ripeti|Repetir",
	"Resume training|Wznów samouczek|Weiter üben|Seguir práctica|Reprendre|Hervatten|Riprendi|Retomar",
	"Practice this trial|Przećwicz tę próbę|Aufgabe üben|Practicar esta prueba|Essayer cette épreuve|Oefen deze proef|Prova questa sfida|Treinar esta prova",
	"Look at the sign and hold|Spójrz na znak i przytrzymaj|Zeichen ansehen und halten|Mira la señal y mantén|Regarde le signe et maintiens|Kijk naar het teken en houd vast|Guarda il segno e tieni premuto|Olha o sinal e mantém",
	"Hold to move|Przytrzymaj, aby ruszyć|Halten zum Bewegen|Mantén para moverte|Maintiens pour avancer|Houd vast om te bewegen|Tieni premuto per muoverti|Mantém para andar"]
static func t(i:int)->String: return UI[i].split("|")[Lang.index]

var practice_wait:=0.
var lesson:=0
var armed:=false
var held:=0.
var chapter:=0
var return_page:="top"
var return_cursor:=0
var from_guide:=false
var instant:=false

func current_trial(app)->int:
	if app.walk and app.walk.trial and not app.walk.trial.solved: return app.walk.trial.id
	if app.zone==53 and app.hunt and app.hunt.stage==2 and app.hunt.trial27 and not app.hunt.trial27.solved: return app.hunt.trial27.id
	return 0

func progress(app)->int:
	var n=app.journal.data.get("training28",0)
	return clampi(int(n),0,7) if typeof(n) in [TYPE_INT,TYPE_FLOAT] else 0

func open(app,auto:=false):
	return_page="top" if auto else app.panel
	return_cursor=0 if auto else app.cursor
	armed=false
	held=0.
	lesson=progress(app)%7
	practice_wait=0.
	var before=app.journal.snapshot()
	app.journal.data.course_active28=true
	app.journal.data.training28=lesson
	app.journal.commit(before)
	app.go("practice")

func leave(app):
	var before=app.journal.snapshot()
	app.journal.data.course_active28=false
	app.journal.commit(before)
	app.go(return_page,return_cursor)

const HOLD_CUE="Hold for|Przytrzymaj przez|Halten für|Mantén durante|Maintiens pendant|Houd vast voor|Tieni per|Mantém durante"
func practice_text(app)->Array:
	var skip:=("B" if app.xr else "ESC")+"   •   "+t(3)
	if lesson==7:
		return [t(0)+"    7 / 7",t(11),"✓   ✓   ✓   ✓   ✓   ✓   ✓","M _ R A    /    59    •    Nightwire → "+("Midnight" if app.english else "Północ"),"A   /   ENTER"]
	var controls:=[t(19)+" ↑",t(20)+" →","L   •   GRIP","R   •   TRIGGER","L ↑    R ↓","L ↑    R ↑","A"] if app.xr else ["W","→","Q","E","E","Q + E","SPACE"]
	var detail:="◆ ".repeat(lesson)+"◇ ".repeat(7-lesson)
	if practice_wait>=5. and not app.journal.data.get("no_tips28",false):
		# Distinguish a held control from a correct action released too soon.
		if not armed: detail="◇   →   "+controls[lesson]
		elif lesson<6: detail="◇   "+HOLD_CUE.split("|")[Lang.index]+"   0.2 s"
		else: detail="◇   "+controls[lesson]+"    × 1"
	if not app.journal.data.get("no_tips28",false):
		if practice_wait>12.: detail+="   "+("◇  →  ◆  →  ◇" if int(practice_wait*2)%2==0 else controls[lesson])
		elif practice_wait<5.: detail+="   /   59    "+[" _ _ _ _"," M _ _ _"," M _ _ _"," M _ R _"," M _ R _"," M I R _"," M I R A"][lesson]
	return [t(0)+"   •   "+t(13)+"   %d / 7"%(lesson+1),t(lesson+4),controls[lesson] if armed else t(12),detail,skip]

# One intentional action per exercise. Neutralize transition presses and
# controller reacquisition. Practice never moves the player or spends an item.
func practice(app,dt:float,move:Vector2,turn:Vector2,grips:Array,valid:Array,palms:Array,action:bool,trigger:float):
	if lesson==7: return
	if not valid[0] or not valid[1]:
		armed=false
		held=0.
		return
	practice_wait+=dt
	if not armed:
		if move.length()<.23 and turn.length()<.23 and maxf(grips[0],grips[1])<.3 and trigger<.3 and not action:
			armed=true
		return
	var good:=false
	match lesson:
		0: good=move.y>.5
		1: good=turn.x>.5
		2: good=grips[0]>.55
		3: good=trigger>.55
		4: good=(palms[0].y>1.31 and palms[1].y<1.07) if app.xr else (grips[1]>.5 and grips[0]<.3)
		5: good=(palms[0].y>1.31 and palms[1].y>1.31) if app.xr else minf(grips[0],grips[1])>.5
		6: good=action
	held=held+dt if good else 0.
	if not good or (lesson!=6 and held<.18): return
	held=0.
	armed=false
	lesson+=1
	practice_wait=0.
	var before=app.journal.snapshot()
	app.journal.data.training28=lesson
	app.journal.commit(before)
	app.redraw()

func rows(app)->Array:
	var n=progress(app)
	return [t(26 if n==7 else 27 if n else 0),t(2)+"   "+app.on_off(not app.journal.data.get("no_tips28",false)),t(17),t(14),t(15)+"   1–35","Undertow   1–10",app.destination(9),app.destination(23),app.destination(15),app.checkin.GUIDE[7][int(app.english)] if Lang.index<2 else Lang.word("Driving"),t(16),Shop.t(8),app.guide65.MODES[int(app.journal.data.get("controls_always65",false)==true)].split("|")[Lang.index],Shop.t(19)]

func choose(app):
	if chapter==0: open(app)
	elif chapter==1:
		var j=app.journal
		var before=j.snapshot()
		j.data.no_tips28=not j.data.get("no_tips28",false)
		j.commit(before)
		reset()
	elif chapter==12:
		var j=app.journal
		var before=j.snapshot()
		j.data.controls_always65=not j.data.get("controls_always65",false)
		if not j.commit(before): app.notice("Błąd zapisu","Save failed")
		app.guide65.reset()
	elif chapter==13: app.parent_menu()
	else: app.go("manual")

func cards(app)->Array:
	var out:=[]
	var en:=int(app.english)
	match chapter:
		2:
			for i in 9:
				var entry=app.checkin.GUIDE[i]
				out.append([Lang.word(entry[en]),Lang.word(entry[2+en])])
			out.append(["GPS",t(21)+"   •   Undertow / Port / "+t(16)])
			out.append([t(15),("L / R   " if app.xr else "Q / E   ")+Words.t(0)+"\n"+t(25)])
			out.append([app.destination(1),Lang.word(app.checkin.GUIDE[5][2+en])])
			out.append([app.destination(15),"2   /   %d"%app.Kit.GEAR.size()+"   •   "+app.destination(4)])
			out.append([Shop.t(8),app.destination(4)+"   →   "+Shop.t(8)+"\n"+Shop.t(14)+"    •    "+Shop.t(21)+" ×3"])
			out.append([app.destination(22),app.destination(4)+"   →   "+Shop.t(8)+"   →   "+Shop.t(6)])
			out.append([app.destination(5),app.destination(0)+"    →    "+app.destination(5)+"\nN ↑    W ←    S ↓    E →"])
			out.append([app.destination(19),app.destination(12)+"   →   "+app.destination(19)+"\n"+Lang.word(app.checkin.GUIDE[5][2+en])])
			if Lang.index<2:
				for row in BONUS: out.append([row[en],row[2+en]])
		3:
			for i in 7: out.append([t(14)+"   %02d"%(i+1),Lang.word(app.Atlas.GOAL[i][en])])
			for i in 7: out.append([app.destination(1)+"   %d"%(i+1),Lang.word(app.Locks.RULES[i][en])])
			for i in 15: out.append(["◈   %d"%(i+1),app.Txt.t(94+i)])
		4,5:
			for i in (35 if chapter==4 else 10):
				var id:int=1+i if chapter==4 else 36+i
				var name:String=Lang.word(app.Atlas.PATHS[id][en]) if chapter==4 else app.Undertow.SITES[i]
				out.append([name,Words.t(id)+"\n"+detail(id)])
		6:
			for row in app.Arcade.CARDS: out.append([Lang.word(row[en]),Lang.word(row[2+en])])
		7:
			for i in 5: out.append([Lang.word(app.Arena.NAMES[i][en]),Lang.word(app.Arena.RULES[i][en])])
			for i in 3: out.append([app.Txt.t(109+i),app.Txt.t(112)])
		8:
			for row in app.Kit.GEAR: out.append([Lang.word(row[en]),Lang.word(row[2+en])])
		9:
			for i in app.Tide.JOBS.size(): out.append([Lang.word(app.Tide.JOBS[i][en]),Lang.word(app.Tide.DETAILS[i][en])])
			for i in 3: out.append([app.Txt.t(41+i),app.Txt.t(44+i)])
			out.append(["Nightwire",("X" if app.xr else "P")+"  •  GPS    /    "+t(21)])
		10:
			for i in [24,25,26,27,28,29,30,31,46]:
				out.append([app.destination(i),team(i)])
		11:
			for i in Shop.ORDER: out.append([Shop.t(i),Shop.t(14) if i not in [0,6] else app.destination(12)+"   •   "+app.destination(0)])
	return out

# The first line of every card is the localized live rule. Extra examples
# explain timing and gestures without using anyone's puzzle seed.
const BONUS:=[
	["Zmiana pasa","Lane changes","▲ to pozycja postaci. Przesuń ją gałką lub A/D.\n◆ to przycisk. Użyj spustu lub Q/E.","▲ marks your lane. Use the stick or A/D.\n◆ marks a pad. Use the trigger or Q/E."],
	["Powtarzanie gestów","Repeating gestures","Podnieś dłoń do klatki lub wyżej i przytrzymaj.\nNa znak pauzy opuść obie dłonie.","Raise a hand to your chest or higher and hold.\nLower both hands for a rest."],
	["Skrzynia","Cargo","Dotknij skrzyni w punkcie zapisu. Na mecie\ndotknij rdzenia dłonią z przesyłką.","Touch the case at the checkpoint. At the finish,\ntouch the core with the hand carrying it."],
	["Skróty i echa","Shortcuts and echoes","Dotknij niebieskiego pola lewą dłonią.\nGdy wróci echo, prawą dotknij złotego.","Touch blue with your left hand. When the echo\nreturns, touch gold with your right hand."],
	["Łowca","Hunter","Gdy oczy są czerwone, zatrzymaj się. Zmień rękę,\nby uniknąć pułapki. A lub spacja wysyła wabik.","Stop at red eyes. Alternate hands to avoid the trap.\nA or Space sends a decoy."],
	["Brama i rytuał","Gate and ritual","W pauzie włącz dodatkowy rytuał. Idź do ◈\ni wykonaj trzy gesty z dolnego paska.","Enable the optional ritual in pause. Go to ◈ and\nperform the three gestures on the bottom strip."],
	["Zaproszenia","Invites","Gdy zobaczysz zaproszenie, trzymaj X i wybierz\nA lub B. Na komputerze użyj J albo N.","When invited, hold X and press A or B.\nOn desktop use J or N."],
	["Ratunek","Rescue","Podejdź do oznaczonego gracza i użyj A.\nPrzy ×2 dwie osoby przytrzymują A razem.","Approach a marked teammate and use A.\nAt ×2 two players hold A together."],
	["Zwiadowca i biegacz","Scout and runner","Sprawdź numer gracza. Zwiadowca wskazuje cel,\na biegacz podchodzi i naciska A.","Check your number. The scout marks a target.\nThe runner approaches and presses A."],
	["Gorąca lawa","Floor is Lava","Znajdź podest przed końcem odliczania.\nPozostań wysoko, aż zagrożenie minie.","Find a platform before the countdown ends.\nStay above the lava until it recedes."],
	["Telefon i zdjęcia","Phone and photos","X lub P otwiera telefon w mieście. W albumie\nzbliż się od południa i spójrz na cel.","X or P opens the city phone. In album mode,\napproach from the south and face the subject."],
	["Rozbitkowie","Castaways","Podejdź pieszo do różowej ikony. Powtarzaj pozy\nobu dłoni. Przy wysokiej wodzie poczekaj.","Walk to the pink icon and mirror both hands.\nWait if the tide is high."],
	["Zamki Undertow","Undertow locks","Przy ◈ użyj A. Zmień kanał lewo lub prawo,\nodczytaj symbol i zatwierdź przez A.","Use A at ◈. Move left or right to tune, read\nthe symbol and confirm with A."],
	["Komfort i śledzenie","Comfort and tracking","Y otwiera menu. W kalibracji ustaw wysokość.\nPo utracie śledzenia puść przyciski i użyj A.","Y opens the menu. Calibrate your height.\nAfter tracking loss release the controls and press A."]]
const HOW:=[
	"",
	"L subtracts, R adds. Wait at 0 for 0.9 s.|L odejmuje, R dodaje. Zostaw 0 na 0,9 s.",
	"Tap the first side, let go, move to the other lane.|Dotknij pierwszej strony, puść i zmień pas.",
	"Wait for ♫ before each tap. Follow the arrow.|Przed każdym ruchem czekaj na ♫. Podążaj za strzałką.",
	"L subtracts 1, R subtracts 2. Never go below 0.|L odejmuje 1, R odejmuje 2. Nie schodź poniżej 0.",
	"An odd number of crosses reverses the arrow.|Nieparzysta liczba krzyżyków odwraca kierunek.",
	"Wait for ∪, then tap the side shown.|Przy ∪ dotknij wskazanej strony.",
	"Follow the arrows with gaps below 1.8 s.|Zmieniaj stronę według strzałek w mniej niż 1,8 s.",
	"Tap ♫, move to ▲, then hold the pad on that side.|Dotknij ♫, przejdź na ▲ i przytrzymaj po tej stronie.",
	"Catch after 55%, then tap the other side.|Złap po 55% paska, potem dotknij drugiej strony.",
	"Start with +1. Use ×2 at least once.|Zacznij od +1. Użyj ×2 przynajmniej raz.",
	"At zero, wait for ✓ and tap either side.|Przy zerze czekaj na ✓ i dotknij dowolnej strony.",
	"L pays 1, R pays 2. Spend every dot.|L płaci 1, R płaci 2. Wykorzystaj każdą kropkę.",
	"Move to ▲ and hold its pad for 0.6 s.|Wejdź na ▲ i przytrzymaj po tej stronie przez 0,6 s.",
	"Tap ♫. Move to ▲ and tap there at ✓.|Dotknij ♫. Stań na ▲ i dotknij tam przy ✓.",
	"L flips both lights. R flips one. Stand on ▲.|L zmienia obie lampy, R jedną. Potem stań na ▲.",
	"Tap once, release, and stay still for 1.6 s.|Dotknij raz, puść i nie ruszaj się przez 1,6 s.",
	"Cross the center between steps. Tap only at ◆.|Po każdym kroku wróć na środek. Dotknij przy ◆.",
	"Reach zero. Press R past 72% of the bar.|Zejdź do zera. Po 72% paska naciśnij R.",
	"Keep water at 1 or 2. Drain with L.|Trzymaj wodę na 1 lub 2. Opróżniaj przez L.",
	"Hold each indicated side for half a second.|Każdą wskazaną stronę przytrzymaj pół sekundy.",
	"Stand still on ▲ at ✓. Keep triggers free.|Stań na ▲ przy ✓. Nie naciskaj spustów.",
	"Find the number different from the first pair.|Wybierz liczbę różną od pierwszej pary.",
	"Hit the moving side twice, away from the turn.|Traf ruchomą stronę dwa razy, z dala od nawrotu.",
	"Tap one side, then the other, then the arrow.|Dotknij obu stron po kolei, potem tej ze strzałką.",
	"Tap once to scan. Choose the side without ⚡.|Dotknij, by skanować. Wybierz stronę bez ⚡.",
	"Hold for 0.55 s. Release for 0.4 s, swap sides.|Trzymaj 0,55 s, puść na 0,4 s i zmień stronę.",
	"Steps alternate 1 and 2. Reach exactly 0.|Kroki zmieniają się z 1 na 2. Traf dokładnie w 0.",
	"Memorize for 2 s. Enter only the missing arrow.|Zapamiętaj przez 2 s. Podaj tylko brakującą strzałkę.",
	"Copy, reverse, then copy again at ✓.|Powtórz, odwróć, potem przy ✓ powtórz.",
	"Wait for the second pair. Pick what changed.|Poczekaj na drugą parę i wskaż zmianę.",
	"Tap twice, change lane, tap the first side.|Dotknij dwa razy, zmień pas, dotknij pierwszej strony.",
	"Pick a side. Repeat the same side at ✓.|Wybierz stronę. Przy ✓ powtórz tę samą.",
	"Finish with R. Never press R twice in a row.|Zakończ przez R. Nie wciskaj R dwa razy z rzędu.",
	"L subtracts, R adds. Track the changing weight.|L odejmuje, R dodaje. Obserwuj zmiany wagi.",
	"Hold past 0.6 s. Release only at ✓.|Przytrzymaj ponad 0,6 s. Puść dopiero przy ✓.",
	"Tap L for weights up to 3, R for heavier bags.|Do 3 włącznie wybierz L. Przy cięższych wybierz R.",
	"Pass, wait 1.5 s, swap sides, then return.|Podaj, czekaj 1,5 s, zmień stronę i wróć.",
	"Press for half a second and release. Repeat.|Naciśnij na pół sekundy, puść i powtórz.",
	"Leave the arrow lane open. Tap the other side.|Zostaw pas strzałki otwarty. Dotknij drugiej strony.",
	"Reach 2 and 2. Release and step back 1 m.|Wyrównaj do 2 i 2. Puść i cofnij się o metr.",
	"Let stamped mail pass. Tap only at □.|Przepuść ostemplowane listy. Naciskaj tylko przy □.",
	"Tap L twice quickly, then R at ✓.|Szybko naciśnij L dwa razy, potem R przy ✓.",
	"Tap, rest for over 1 s, tap the opposite side.|Dotknij, odczekaj ponad sekundę i zmień stronę.",
	"Stand on ▲ while holding the opposite pad.|Stań na ▲ i przytrzymaj po przeciwnej stronie.",
	"Follow, invert, then cut with either side at ✓.|Powtórz, odwróć, przy ✓ przetnij dowolną stroną."]
static func detail(id:int)->String:
	if Lang.index<2: return HOW[id].split("|")[Lang.index]
	return Words.t(0)+"    •    L ←    → R"

static func team(id:int)->String:
	match id:
		24: return Lang.word(["Rozświetl trzy pola • solo lub 2–30 osób","Light three pads • solo or 2–30 players"][int(Lang.index!=1)])
		25,26: return Lang.word(["Ukryj się do końca rundy","Hide until time runs out"][int(Lang.index!=1)])+"\n"+Lang.word(["Podejdź do gracza, aby go złapać","Get close to catch a player"][int(Lang.index!=1)])
		27: return Lang.word(["Zatrzymaj się na złotym polu","Stay on the gold pad"][int(Lang.index!=1)])+"  •  12 s"
		28: return Lang.word(["A • buduj lub usuń czwartym kliknięciem","A • build or remove on fourth press"][int(Lang.index!=1)])
		29: return Lang.word(["A lub ruch dłoni do przodu • strzał","A or forward hand motion • shoot"][int(Lang.index!=1)])
		30,31: return preload("res://scripts/phrases.gd").t(58+id-30)
	return Lang.word(["Podejdź do gracza, aby go złapać","Get close to catch a player"][int(Lang.index!=1)])

var context:=[]
var elapsed:=0.
var remaining:=0.
var threshold:=18.
var errors:=0
var closest:=INF
var cooldown:=0.
var delay:=0.
var message:=""
var level:=0
func reset():
	context=[]
	remaining=0.
	elapsed=0.
	threshold=18.
	closest=INF
	errors=0
	cooldown=0.
	delay=0.
	message=""
	level=0

# Detect a real change of objective, movement towards a target, or a retry.
# Walking in circles, turning, score clocks and changing HUD text do not count.
func observe(dt:float,key:Array,distance:float,mistakes:int,tip:String,short:=false):
	if key!=context:
		reset()
		context=key
		errors=mistakes
		threshold=8. if short else 18.
		closest=distance
		return
	if distance<closest-.65:
		closest=distance
		elapsed=0.
		remaining=0.
		message=""
	var retry:=mistakes>errors
	errors=mistakes
	elapsed+=dt
	remaining=maxf(0.,remaining-dt)
	cooldown=maxf(0.,cooldown-dt)
	if not remaining: message=""
	elif tip: message=tip
	if not tip or cooldown>0: return
	if elapsed>=threshold or (retry and mistakes>=2):
		message=tip
		remaining=6.
		cooldown=10. if short else 20.
		elapsed=0.
		level+=1
		threshold=13. if short else 30.

func gesture(pose:int)->String:
	return ["L ↑   R ↓","L ↓   R ↑","L ↑   R ↑","L ↓   R ↓"][pose]+"    •    0.8 s"

func bearing(a,at:Vector3,target:Vector3)->String:
	var d:Vector3=a.rig.basis.inverse()*(target-at)
	return (("←" if d.x<0 else "→") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓"))+"  %.1f m"%d.length()

func trial(dt:float,q,base:Array):
	var tip:=detail(q.id)
	if level>=1 and q.id in [3,6,9,21,32,35,37,43]: tip=Words.t(q.id)+"  •  "+q.cue
	if q.id==1: tip=("L   −1" if q.value>0 else "R   +1") if q.value else t(23)+"   0.9 s"
	elif q.id==4: tip="L   −1" if q.value==1 else "R   −2"
	elif q.id==11 and not q.value: tip="✓    →    L / R"
	observe(dt,base+[q.id,q.phase],INF,q.errors,tip,true)

func tick(a,dt:float):
	if a.spatial_active(): return
	if a.journal.data.get("no_tips28",false) or a.blocked:
		if context: reset()
		return
	if a.paused or a.panel not in ["","court","round","key"] or a.room.can_answer(): return
	delay+=dt
	if delay<.2: return
	dt=delay
	delay=0.
	var key:=[a.zone,a.panel]
	var en:=int(a.english)
	var w=a.walk
	var h=a.hunt
	if a.panel=="round":
		observe(dt,key+[a.game_id,a.mini.hits,a.mini.phase],INF,a.mini.missed,Lang.word(a.Arcade.CARDS[a.game_id][2+en]),true)
	elif a.panel=="court":
		observe(dt,key+[a.sport,a.court.hits],INF,a.court.misses,Lang.word(a.Arena.RULES[a.sport][en]),true)
	elif a.panel=="key":
		observe(dt,key+[a.puzzle.index,a.puzzle.step],INF,a.puzzle.misses,Lang.word(a.Locks.RULES[a.puzzle.index][en]),true)
	elif a.zone==0:
		var step:int=a.game.phase
		var goal:float=[a.Rules.LEFT.z+.48,a.Rules.RIGHT.z+.48,a.Rules.FINISH,a.Rules.FINISH][step]
		# One tap, not four. The four beats mark the delay between cues.
		var tip:String=a.guide65.duet_cue(a)
		if a.xr and not a.guided_pad and step<2 and absf(goal-a.game.z)<=.29: tip=a.hint.text
		observe(dt,key+[step],absf(goal-a.game.z),a.game.misses,tip,true)
	elif w:
		key.append_array([w.count,w.goal,w.returning,w.pieces,w.cargo_hand,w.crossed,w.gear.carrying,w.gear.installed])
		if w.boss and w.boss.active:
			var pose:int=3 if w.boss.release else w.boss.pattern[w.boss.index]
			observe(dt,key+["boss",w.boss.index,w.boss.release],INF,0,gesture(pose),true)
		elif w.scene_lock.active:
			observe(dt,key+["gate",w.scene_lock.index],INF,0,gesture(w.scene_lock.pattern[w.scene_lock.index]),true)
		elif w.exploring() and (w.mode!=3 or w.cargo_hand>=0):
			var b=w.basin
			observe(dt,key+["basin",b.step,b.load_index,b.done,int(b.laps)],w.pos.distance_to(w.target()),0,b.hint(en==0),true)
		elif w.trial and w.trial.active and not w.trial.solved:
			trial(dt,w.trial,key)
		else:
			var dest:Vector3=w.target()
			var tip:String=Lang.word(a.Atlas.GOAL[w.mode][en])
			if w.mode==3 and w.cargo_hand<0:
				dest=w.last_safe
				tip=a.line("Dotknij skrzyni przy punkcie zapisu","Touch the case at the checkpoint")
			elif w.gear.carrying>=0:
				dest=w.gear.SOCKET
				tip=a.line("Puść nad złotym gniazdem","Release above the gold socket")
			elif w.gear.hanging and not w.gear.installed:
				dest=w.gear.LENS
				tip=a.line("Lina • wspinaj się po soczewkę","Rope • climb for the lens")
			elif w.trap: tip=a.line("Słuchacz! A • zwab go echem","Listener! A • send a decoy")
			elif not w.crossed and dest.distance_to(w.pos)<1.4:
				dest=dest.lerp(w.points[w.goal+(1 if w.returning else -1)],.5)
				tip=t(22)
			elif w.mode==5: tip=Lang.word(a.Atlas.GOAL[0][en])+"   "+("L" if w.goal%2 else "R")
			elif w.mode==6 and w.goal<w.points.size()-1: tip=Lang.word(a.Atlas.GOAL[0][en])
			elif w.trial and not w.trial.solved: tip=t(24)
			observe(dt,key,w.pos.distance_to(dest),w.falls,bearing(a,w.pos,dest)+"   "+tip)
	elif a.zone==53:
		if h.trial27 and h.trial27.active and not h.trial27.solved and h.stage==2:
			trial(dt,h.trial27,key+[h.site])
		else:
			var dest:Vector3=h.center(h.order[h.stage])
			var tip:=t(21)+"   •   "+t(24) if a.xr and a.setting("wrist_map") else t(24)
			if h.lock.opened:
				tip="←  /  →   "+("A   ✓" if h.lock.allowed(h) else "↻")

			elif h.pos.distance_to(dest)<1.55: tip="A  /  SPACE   ◈"
			observe(dt,key+[h.site,h.stage,h.lock.opened],h.pos.distance_to(dest),h.lock.wrong+h.hits,tip)
	elif h and a.city:
		observe(dt,key+[h.district,h.roof,h.stop,a.journal.total("seal")],INF,0,h.info(a)[3])
	elif h and a.zone==49:
		var tip:String=h.info(a)[3]
		if h.task>=0: tip=bearing(a,h.pos,h.destination())+"   "+tip
		observe(dt,key+[h.task,h.stage,h.climb],INF,0,tip)
	elif h and a.zone in range(50,53):
		if h.chapter==1 or h.finished:
			observe(dt,key+[h.stage,h.finished],INF,h.caught,"A / SPACE    •    "+h.info(a)[3])
			return
		var dest:Vector3=h.anchors[h.stage]
		observe(dt,key+[h.stage,h.finished],h.pos.distance_to(dest),h.caught,bearing(a,h.pos,dest)+"   "+h.info(a)[3])
	elif h and a.zone in range(54,57):
		observe(dt,key+[h.score],INF,h.shots,a.Txt.t(112),true)
	elif h and a.zone in range(38,46):
		if h.phase!=2 and a.zone!=42:
			reset()
			return
		var tip:String=team(24 if a.zone==38 else a.zone-14)
		if a.zone==38:
			if h.pursuit: tip=team(46)
			elif h.step<3: tip=bearing(a,h.pos,h.PADS[h.step])+"   "+team(27).split("  •")[0]
		observe(dt,key+[h.round_id,h.step,h.phase],INF,0,tip)
	elif a.city:
		var c=a.city
		var dest:Vector3=c.target()
		var tip:String=Lang.word(c.DETAILS[c.job][en])
		var strand=a.world.strand
		var tour=a.world.tour
		var phone=a.phone
		key.append_array([strand.step,strand.beat,tour.mode,tour.count,phone.mode,phone.album,phone.clears])
		if a.street and a.street.night.active(a):
			dest=a.street.night.destination()
			tip=("X" if a.xr else "P")+"  •  Nightwire  /  GPS"
		elif phone.mode>=0:
			dest=phone.target
			tip=a.line("Wejdź od południa i wyceluj wzrokiem","Enter from the south and aim with your gaze") if phone.mode==0 else a.line("Zatrzymaj się przy sygnale","Stop at the signal")
		elif tour.mode>=0:
			dest=tour.guide
			tip=a.line("Wejdź od południa i dotknij lampy","Enter from the south and touch the lamp") if tour.mode==0 else t(24)
		elif strand.active(c,a.room.seat!=0):
			dest=strand.target()
			tip=gesture(strand.request()) if strand.close else a.line("Idź pieszo do różowego znaku. Powtórz gesty.","Walk to the pink marker. Mirror the signals.")
		elif a.street and a.street.label(a)!="":
			tip=a.street.label(a)
		elif c.foot: tip=t(21) if a.xr and a.setting("wrist_map") else "X  /  P  •  GPS"
		elif c.job==5 and not c.deciphered and not c.seals: tip=c.hint(en)
		elif dest==Vector3.ZERO: tip=a.line("Wróć do garażu","Return to garage")
		if level>0 and dest.distance_to(c.pos)>2. and not (c.job==5 and not c.deciphered):
			tip=bearing(a,c.pos,dest)+"   "+tip
		observe(dt,key+[c.job,c.load_mask,c.seals,c.foot,c.deciphered],c.pos.distance_to(dest),0,tip)
	elif a.zone==-1 and a.world:
		observe(dt,key+[a.world.station.near],INF,0,("A  /  ENTER" if a.world.station.near>=0 else "B  /  ESC   •   "+a.destination(0)))

# This isolated instance runs the campaign's exact rule and timing. It has
# no world, rewards, personal lock code, collisions or replication.
const Crossing=preload("res://scripts/crossing.gd")
var exercise
var page:=0
var lane:="•"
var free_input:=false
func drill(app,id:int,leg:=0):
	page=id-1 if id<=35 else id-36
	free_input=false
	lane="•"
	exercise=Crossing.new(id,leg,28,Vector3.ZERO,Vector3.FORWARD)
	app.go("drill")
func sample_drill(dt:float,axis:Vector2,side:int,valid:bool):
	if not exercise or exercise.solved: return
	if not valid:
		free_input=false
		return
	if not free_input:
		if side<0 and axis.length()<.23: free_input=true
		return
	var position:=Vector3.ZERO
	lane="•"
	if axis.y<-.6 and exercise.id==40:
		position=Vector3.BACK
		lane="↓"
	elif absf(axis.x)>.45:
		position=Vector3.RIGHT*signf(axis.x)*.36
		lane="←" if axis.x<0 else "→"
	exercise.remote=side
	exercise.update(minf(dt,.08),position,[Vector3.UP*2,Vector3.UP*2])

func drill_text(app)->Array:
	var q=exercise
	var tip:=detail(q.id)
	var title:String=q.cue if free_input else t(12)
	var info:="▲  "+lane+"    •    × %d"%q.errors
	var control:="L / R   "+Words.t(0)+"    •    "+t(19)+"    •    B" if app.xr else "Q / E    •    A / S / D    •    ESC"
	if q.penalty>0.: title="×    "+t(23)
	if q.solved:
		title="✓    "+Words.t(q.id)
		info="◆ ".repeat(q.leg+1)+"◇ ".repeat(2-q.leg)
		tip=t(18) if q.leg<2 else Shop.t(19)
		control="A / ENTER    •    B / ESC"
	return [t(15)+"   %02d    •    %d / 3"%[q.id,q.leg+1],title,info,tip,control]
