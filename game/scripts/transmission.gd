extends RefCounted
const Lang=preload("res://scripts/locale_book.gd")

# A gesture lock uses relative hand height. Hands stay below shoulder level.
const LINES := [
	[["Sygnał pochodzi z pustej kabiny.","The call comes from an empty booth."],["Maszt nadaje sekundę przed nami.","The mast broadcasts a second ahead."],["Trzeci głos to ostrzeżenie.","The third voice is a warning."]],
	[["Ktoś zaszył nadajnik w pestce.","Someone stitched a radio into a seed."],["Każdy owoc pamięta czyjeś imię.","Each fruit remembers a name."],["Korzenie prowadzą pod karuzelę.","The roots reach beneath the carousel."]],
	[["Na afiszu jest jutrzejsza data.","The poster carries tomorrow’s date."],["Kasjerka policzyła o jedną osobę za dużo.","The ticket clerk counted one too many."],["Bilet prowadzi do Archiwum.","The ticket leads to the Archive."]],
	[["W aktach brakuje jednej sekundy.","One second is missing from the records."],["Ktoś nagrał nasze pożegnanie.","Someone recorded our goodbye."],["Odtwórz je na pustej scenie.","Play it on the empty stage."]],
	[["Dubler pamięta wcześniejszą noc.","The double remembers an earlier night."],["Przy każdym dźwięku znika jedna twarz.","One face vanishes with each note."],["Nie kończ ostatniego taktu.","Leave the last beat unfinished."]],
	[["Słuchacz to echo zaginionych.","The Listener is the echo of the lost."],["Nie odpowiadaj na ostatni dzwon.","Do not answer the final bell."],["Zostań w ciszy. Ktoś dokończy gest.","Stay silent. Someone will finish the gesture."]]]
const NAMES := [["Nadajnik","Transmitter"],["Waga","Scales"],["Parada","Parade"],["Izolator","Insulator"],["Lustro","Mirror"],["Wahadło","Pendulum"]]
const PROMPT := [["Podnieś lewą dłoń","Raise left hand"],["Podnieś prawą dłoń","Raise right hand"],["Obie dłonie w górę","Raise both hands"],["Opuść obie dłonie","Lower both hands"]]
var id:=0
var sector:=0
var pattern: Array=[]
var index:=0
var hold:=0.
var active:=false
var done:=false
var watch:=0.
var boosted:=false
var tone:=0
var hint_time:=0.
var reveal:=0
var lever:=0.

func _init(stage:int,world:int):
	id=stage
	sector=world
	var a:=id%2
	pattern=[[a,1-a,2],[2,3,a],[1-a,2,a],[3,a,1-a],[a,1-a,a],[a,2,3]][sector]

	# 36 distinct triples with a required change of pose at each step.
	if stage in range(1,36):
		var code:=(stage*13+2)%36
		var first:=code/9
		var second:=(first+1+code/3%3)%4
		pattern=[first,second,(second+1+code%3)%4]

func high(hand)->bool:
	return hand is Vector3 and hand.y>1.31

func step(dt:float,palms:Array)->bool:
	if not active: return done
	watch+=dt
	if palms[0]==null or palms[1]==null:
		hold=0.
		return false
	var l:=high(palms[0])
	var r:=high(palms[1])
	var value:=2 if l and r else (0 if l else (1 if r else 3))
	var time_goal:float=[.4,.75,.32,.52,.45,.72][sector]
	if boosted: time_goal*=.68
	var open:=sector!=3 or fmod(watch,2.4)<1.9
	lever=move_toward(lever,float(int(r)-int(l)),dt*5)
	if value==pattern[index] and open: hold+=dt
	elif value!=pattern[index]: hold=0.
	if hold>=time_goal:
		hold=0.
		index+=1
		tone+=1
		if index==3:
			done=true
			active=false
	return done

func prompt(en:int)->String:
	if not active: return ""
	if sector==3 and fmod(watch,2.4)>=1.9: return Lang.word(["Iskra! Czekaj","Spark! Wait"][en])
	return "%s   %d/3   •   %s"%[Lang.word(NAMES[sector][en]),index+1,Lang.word(PROMPT[pattern[index]][en])]
