extends RefCounted

# Interlock for start, a runtime overlay, or loss of both Touch controllers.
# Never replay an input that was held as the user left the application.
var locked:=true
var neutral:=false
var settled:=0.
var absent:=0.
var first:=true
var losses:=0
var frames:=0
var slow:=0
var peak:=0.
var elapsed:=0.
var left:=false
var right:=false

func reset_stats():
	frames=0
	over72=0
	over90=0
	histogram.fill(0)
	slow=0
	peak=0
	elapsed=0
	losses=0

func sample(seconds:float):
	if seconds<=0 or not is_finite(seconds): return
	if histogram.is_empty(): histogram.resize(251)
	histogram[mini(250,ceili(seconds*1000))]+=1
	if seconds>1./72: over72+=1
	if seconds>1./90: over90+=1
	elapsed+=seconds
	frames+=1
	peak=maxf(peak,seconds)
	if seconds>.020: slow+=1

func interrupt():
	if not locked: losses+=1
	locked=true
	settled=0
	neutral=false
	absent=0

func poll(dt:float,tracking:Array,centered:bool,confirm:bool)->bool:
	left=tracking[0]
	right=tracking[1]
	if not locked:
		absent=absent+dt if not left and not right else 0.
		if absent>.45: interrupt()
		return not locked
	if not left or not right:
		neutral=false
		settled=0
		return false
	if not centered:
		settled=0
		neutral=false
		return false
	settled+=dt
	if not confirm and settled>.32: neutral=true
	if confirm and neutral:
		locked=false
		first=false
		return true
	return false

func reason(en:int)->String:
	if not left and not right: return ["Porusz obiema dłońmi przed goglami","Move both controllers in front of you"][en]
	if not left: return ["Sprawdź lewy kontroler","Check left controller"][en]
	if not right: return ["Sprawdź prawy kontroler","Check right controller"][en]
	if not neutral: return ["Puść drążki, chwyty i przyciski","Release sticks, grips and buttons"][en]
	return ["A   •   Rozpocznij" if first else "A   •   Wznów","A   •   Begin" if first else "A   •   Resume"][en]

const GUIDE:=[
	["Pierwsze kroki","Getting started","Chwyć poręcz albo użyj lewej gałki.\nDotknij lewego stroika. Po 4 uderzeniach dotknij prawego.","Pull a rail or use the left stick.\nTouch the left pad. After 4 beats touch the right one."],
	["Poruszanie","Movement","Lewa gałka porusza. Prawa obraca w bok.\nZłap obiema dłońmi i ciągnij. B lub Y otwiera menu.","Left stick moves. Right stick turns.\nGrip and pull with both hands. B or Y opens the menu."],
	["Dzwonnica","Bell tower","A usuwa echo. B zaczyna od nowa. X zatrzymuje grę.\nY otwiera menu. Po duecie przejdź przez most.","A clears echo. B restarts. X pauses.\nY opens the menu. After the duet cross the bridge."],
	["Na trasie","On the trail","Dotykaj złotych znaczników. A odciąga potwora.\nPrzy bramie podnoś i opuszczaj dłonie według znaków.","Touch gold markers. A lures the hunter away.\nAt gates, raise and lower your hands as shown."],
	["Soczewka","Lens","Chwyć linę i podciągnij się. Drugą ręką weź soczewkę.\nPuść ją nad złotym gniazdem, aby chronić grupę.","Grip the rope and climb. Take the lens with your free hand.\nRelease it over the gold socket for group protection."],
	["Sekrety","Secrets","Spójrz też za siebie. Zajrzyj do Tropów na stacji.\nKażdy rozwiązuje swoją zagadkę, krok po kroku.","Look behind you. Read Rumours at the station.\nEveryone solves their own puzzle, one step at a time."],
	["Ekipa i głos","Crew and voice","Połącz się z prywatnym pokojem. Mikrofon jest opcjonalny.\nWybierz osobę, aby ją wyciszyć lub zgłosić.","Join a private room. Microphone is optional.\nSelect a player to mute or report them."],
	["Za kierownicą","Driving","Lewa gałka prowadzi. A hamuje. B otwiera misje.\nWróć pod turkusowy dach, zanim woda odetnie drogę.","Drive with the left stick. A brakes. B opens missions.\nReturn to the teal roof before the road floods."],
	["Komfort","Comfort","W menu wybierz kalibrację i ustawienia komfortu.\nZrób przerwę, jeśli poczujesz dyskomfort.","Use calibration and comfort in the menu.\nTake a break if you feel uncomfortable."],
	["Wróć","Back","",""]]

# Gameplay frame intervals. No player, sensor, peer, or device identifiers.
var histogram:=PackedInt32Array()
var over72:=0
var over90:=0

func percentile(percent:int)->int:
	if frames==0: return 0
	var left_to_count:=ceili(frames*percent/100.)
	for i in histogram.size():
		left_to_count-=histogram[i]
		if left_to_count<=0: return i
	return 250

func snapshot()->Dictionary:
	return {"frames":frames,"seconds":elapsed,"p95_ms":percentile(95),"p99_ms":percentile(99),
		"peak_ms":peak*1000,"over_72_hz":over72,"over_90_hz":over90,"interruptions":losses}

func export_local()->bool:
	var file:=FileAccess.open("user://frame-times.json",FileAccess.WRITE)
	if not file: return false
	var summary:=JSON.stringify(snapshot())
	file.store_string(summary)
	file.flush()
	var ok:=file.get_error()==OK
	file.close()
	# Only a deliberate export emits the aggregate counters into the app log.
	if ok and OS.has_feature("android"): print("BBU110_FRAMES ",summary)
	return ok
