extends RefCounted
# First seven levels teach one original spatial skill each. Each subsequent
# encounter has its own score. A-I are local compass cells. T traverses
# the whole gallery via its two ramps. A score never grants an atlas gate.
const SCORES:=[
	["","",""],["","",""],["","",""],["","",""],["","",""],["","",""],["","",""],["","",""],
	["Otwórz dach szklarni","Open the greenhouse roof","DL FR EB ED"],
	["Złap i zasadź nasiona","Catch and plant seeds","AM GD CM ID ES"],
	["Uruchom windę obsługi","Start the freight lift","HS TB FL"],
	["Rozkręć karuzelę","Spin up the carousel","BG FG HG DG BB"],
	["Zważ nagrody","Balance the prizes","GL IR ED EB ES"],
	["Ukryj się przed reflektorem","Dodge the spotlight","AW EQ IW"],
	["Poprowadź paradę","Lead the parade","GM HQ IM FQ CM"],
	["Nakreśl błyskawicę","Trace a lightning bolt","AG BG DG FG HG IR"],
	["Ucisz trzy regały","Silence three shelves","AS BS CS ED"],
	["Wpisz kod krokami","Enter a footstep code","EG DL EG BR EG HL"],
	["Odwróć deszcz","Reverse the rain","HD ED BB TB"],
	["Uziem burzę","Ground the storm","CM EL AM ER ED"],
	["Dyryguj orkiestrą","Conduct the orchestra","EL ER EB ED EB"],
	["Przemknij pod sceną","Sneak under the stage","GQ EW CQ BD"],
	["Ucisz widownię","Silence the crowd","AL GR TS CR IL"],
	["Złap dublera na bis","Catch the double twice","DM FS FM DS"],
	["Podnieś i opuść kurtynę","Raise and lower the curtain","DB FB TS FD DD"],
	["Nastaw zwrotnice","Set the rail switches","HL EG CR EG BL"],
	["Weź sześć oddechów","Take six breaths","GS EB HS ED IS EB"],
	["Złóż wskazówki","Rebuild the clock hands","BM HR DM FL EB"],
	["Powtórz echo wstecz","Reverse the echo","AL BR CD CR BL AR"],
	["Zatrzymaj ostatnią sekundę","Stop the last second","EM EW ED ES"],
	["Odwróć polaryzację","Reverse the polarity","CB GD AD IB TB"],
	["Obudź korzenie","Wake the roots","GD ID EM AB CB"],
	["Dogoń trzynasty wagon","Catch car thirteen","GM FW TM"],
	["Narysuj pustą stronę","Outline the blank page","AG CG IG GG AS"],
	["Zamień maski miejscami","Trade masks","DL TR FL DR EB"],
	["Zamknij pętlę czasu","Close the time loop","BS FM TB DM BS ED"]]
const CUES:={
	"G":["Przejdź","Pass through"],"S":["Stań bez ruchu","Stand still"],
	"L":["Tylko lewa ↑","Left only ↑"],"R":["Tylko prawa ↑","Right only ↑"],
	"B":["Obie dłonie ↑","Both hands ↑"],"D":["Obie dłonie ↓","Both hands ↓"],
	"M":["Złap ruchomy cel","Catch moving target"],"W":["Stań na zielonym","Stop on green"],
	"Q":["Dojdź i wycisz ruch","Approach and settle"]}
var title:Array
var score:=[]
var index:=0
var hold:=0.
var age:=0.
var green:=false
var top:=false

func _init(id:int):
	title=SCORES[id]
	for command in title[2].split(" ",false):
		if command[0]=="T":
			top=true
			score.append_array(["JG","KG",command,"UG","VG"])
		else: score.append(command)

func reset():
	index=0
	age=0.
	hold=0.
	green=false

func cue()->String:
	return score[index][1] if index<score.size() else ""

func hint(pl:bool)->String:
	var i:=0 if pl else 1
	var text:String=CUES[cue()][i]
	if cue()=="W" and not green: text=["Czekaj na zielone","Wait for green"][i]
	if score[index][0] in ["J","K","U","V"]: text=["Idź rampą","Follow ramp"][i]
	return "%s • %s %d/%d"%[title[i],text,index+1,score.size()]

func destination(b,letter:String)->Vector3:
	var g=b.gallery
	match letter:
		"J": return g.foot(-.45,-g.gap)
		"K": return g.foot(g.run+.72,-g.gap)
		"T": return g.foot(g.run+g.depth*.5,0.)
		"U": return g.foot(g.run+.72,g.gap)
		"V": return g.foot(-.45,g.gap)
	var spot:="ABCDEFGHI".find(letter)
	return b.centre+Vector3(spot%3-1,0,spot/3-1)*minf(b.radius,3.55)

func aim(b)->Vector3:
	if index>=score.size(): return b.finish
	var p:=destination(b,score[index][0])
	if cue()=="M":
		var sign_x:=signf(b.centre.x-p.x)
		var sign_z:=signf(b.centre.z-p.z)
		p+=Vector3(cos(age*1.35)+sign_x,0,sin(age*1.35)+sign_z)*.93
	return p

func advance(b,w,dt:float,hands:Array,speed:float)->bool:
	age+=dt
	green=fmod(age,2.4)>.95
	var c:=cue()
	var near:bool=w.pos.distance_to(aim(b))<(.48 if c=="G" else .76)
	var still:=speed<.17
	var valid:bool=hands[0] is Vector3 and hands[1] is Vector3
	var left:bool=valid and hands[0].y-w.lift>1.3
	var right:bool=valid and hands[1].y-w.lift>1.3
	var ready:=false
	var need:=.28
	match c:
		"G","M":
			ready=true
			need=0.
		"S":
			ready=still
			need=.94
		"W": ready=green and still
		"Q":
			ready=still and b.alert<=0.
			need=.62
		"L": ready=valid and left and not right
		"R": ready=valid and right and not left
		"B": ready=left and right
		"D": ready=valid and not left and not right
	if not near or not ready:
		hold=0.
		return false
	hold+=dt
	if hold<need: return false
	index+=1
	hold=0.
	age=0.
	return true
