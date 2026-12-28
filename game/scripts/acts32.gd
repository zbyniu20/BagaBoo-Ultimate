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
	["Dogoń trzynasty wagon","Catch car thirteen","GM FW TM"],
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
var route:int
var phase:=0
var charge:=0.
var trail:=0.
var memory:=[]
var latched:=""
var stable:=Vector2.ZERO
var previous_pose:=""
var mark:=""
var locked:=false

func reset_step():
	phase=0
	charge=0.
	trail=0.
	hold=0.
	age=0.
	green=false
	latched=""
	stable=Vector2.ZERO
	previous_pose=""
	locked=false

func _init(id:int):
	route=id
	title=SCORES[id]
	for command in title[2].split(" ",false):
		if command[0]=="T":
			top=true
			score.append_array(["JG","KG",command,"UG","VG"])
		else: score.append(command)

func reset():
	index=0
	memory.clear()
	mark=""
	reset_step()

func transit()->bool:
	return index<score.size() and score[index][0] in ["J","K","U","V"]

func cue()->String:
	if index>=score.size(): return ""
	var raw:String=score[index][1]
	if transit(): return raw
	match route:
		8: return "D" if index<2 and not phase else raw
		9: return "B" if raw=="M" else raw
		10: return "D" if raw=="B" and not phase else raw
		11: return ["G","L","R","L","B"][index]
		12: return ("L" if charge<-.12 else ("R" if charge>.12 else "S")) if index==4 else raw
		13: return "S" if raw=="W" else raw
		14: return "G" if raw=="M" else raw
		15: return raw
		16: return "D" if raw=="S" else raw
		17: return raw
		18: return "D" if index<2 or phase else "B"
		19: return "B" if raw=="M" else raw
		20: return raw if green and phase else ("B" if raw=="D" else "D")
		21: return "D"
		22: return "S" if raw=="S" else raw
		23: return ("L" if cos(age*1.9)>0. else "R") if raw=="M" else raw
		24: return ("B" if phase%2==0 else "D") if raw!="S" else "S"
		25: return "?" if index==0 else ("R" if mark=="L" else "L") if index==2 else raw
		26: return ("B" if index%2==0 else "D")
		27: return "B" if raw=="M" else raw
		28: return "?" if index<3 else (memory[5-index] if memory.size()==3 else raw)
		29: return "D" if index==0 else raw
		30: return ("D" if raw=="B" else "B") if not phase else raw
		31: return ("D" if phase==0 else "B") if raw=="M" else raw
		32: return "S" if score[index][0]=="T" else raw
		33: return "L" if index<4 else "R"
		34:
			if index==0: return "?"
			return mark if index in [6,8] else ("R" if mark=="L" else "L")
		35: return "?" if index==0 else (mark if index==score.size()-1 else raw)
	return raw

func hint(pl:bool)->String:
	if index>=score.size(): return ""
	var i:=0 if pl else 1
	var text:String=CUES.get(cue(),["Wybierz L lub R","Choose L or R"])[i]
	var action=title[i]
	if transit(): text=["Idź rampą","Follow ramp"][i]
	elif route==28:
		action=(["Zapamiętaj","Record"][i] if index<3 else ["Odtwórz od końca","Play backwards"][i])
		if not phase: text=["Opuść obie dłonie","Lower both hands"][i]
		elif index<3: text+="  "+" ".join(memory)
		elif not locked: text=["Z pamięci • L / R","From memory • L / R"][i]
	elif route==9 and score[index][1]=="M": text=["Łap, gdy spada ↑↑","On descent • ↑↑"][i]
	elif route==10 and cue()=="B": text+="  %d%%"%int(charge*100)
	elif route==11 and index in [1,2,3]: text=["Łuk • ","Arc • "][i]+text
	elif route==12 and index==4 and cue()=="S": text=["Stój • ręce równo","Still • hands level"][i]
	elif route==13 and not green: text=["Czekaj poza wiązką","Wait clear of beam"][i]
	elif route==14 and index>0 and cue()=="G": text=["Trzymaj się blisko","Stay close"][i]
	elif route==15 and cue()=="G": text=["Idź po linii","Follow the line"][i]
	elif route==16 and index<3: text=["Opuść i zatrzymaj dłonie","Lower and steady hands"][i]
	elif route==17 and cue()!="G" and not phase: text=["Naciśnij próg","Step on strip"][i]
	elif route==18 and score[index][1]=="B":
		text=["Spuść ciśnienie ↓↓","Release ↓↓"][i] if phase else (["Napełnij ↑↑ ","Fill ↑↑ "][i]+"%d%%"%int(charge*100))
	elif route==19 and score[index][1]=="M": text=["Łap bliżej środka ↑↑","Catch near centre ↑↑"][i]
	elif route==20: text=(["Teraz • ","Now • "][i] if green and phase else ["Czekaj • ","Wait • "][i])+text
	elif route==22: text=["Cicho • ","Quiet • "][i]+text
	elif route==21: text=["Idź z rękami w dole","Keep hands down"][i]
	elif route==23 and score[index][1]=="M": text=["Złap • ","Catch • "][i]+text
	elif route==24 and cue()!="S": text=["Pociągnij ","Pull "][i]+str(1+int(phase/2))+"/2  "+text
	elif route==25 and cue()=="G": text=["Tor ","Rail "][i]+mark
	elif route==26: text=(["Wdech ↑↑","Inhale ↑↑"][i] if index%2==0 else ["Wydech ↓↓","Exhale ↓↓"][i])+"  %.1f s"%maxf(0.,(.76 if index%2==0 else 1.24)-hold)
	elif route==27 and score[index][1]=="M": text=["Zatrzymaj w środku","Stop at centre"][i]+" • "+text
	elif route==29 and index==0: text=["Zastygnij ↓↓","Freeze ↓↓"][i]
	elif route==30: text=(["Odwróć • ","Reverse • "][i] if phase else "")+text
	elif route==31 and score[index][1]=="M": text=["Pompuj ","Pump "][i]+str(1+int(charge/.34))+"/3  "+text
	elif route==32 and cue()=="W" and not green: text=["Poczekaj na wagon","Wait for car"][i]
	elif route==33: text=["Rysuj • ","Draw • "][i]+text
	elif route==34 and index>0: text=["Lustro • ","Mirror • "][i]+text
	elif route==35 and index==score.size()-1:
		text=(["Powtórz • ","Repeat • "][i]+text if green else ["Czekaj na sygnał","Wait for cue"][i])
	return "%s • %s %d/%d"%[action,text,index+1,score.size()]

func destination(b,letter:String)->Vector3:
	var g=b.gallery
	match letter:
		"J": return g.foot(-.45,-g.gap)
		"K": return g.foot(g.run+.72,-g.gap)
		"T": return g.foot(g.run+g.depth*.5,0.)
		"U": return g.foot(g.run+.72,g.gap)
		"V": return g.foot(-.45,g.gap)
	var spot:="ABCDEFGHI".find(letter)
	# Use the same anchors for painted pads, moving targets and completion.
	# Keep the landing, ramps and the centre fixed for saved scores.
	var x:=float(spot%3-1)
	var z:=float(spot/3-1)
	var offset:=Vector3(x,0,z)
	match b.region:
		0: offset=Vector3(x*.68,0,z*.8+x*.2)
		1: offset=Vector3(x*(1.-absf(z)*.29),0,z*(1.-absf(x)*.22))
		2: offset=offset.normalized() # carousel
		3: offset=Vector3(x,0,z*.61) # three long shelving aisles
		4: offset=Vector3(x*(.79+.2*z),0,z*.8-.19*x*x) # fan facing the stage
		5: offset=Vector3(x*.66+z*.31,0,z*.67-x*.31)
	return b.centre+offset*minf(b.radius,3.55)

func anchor(b,step:int)->Vector3:
	if route==25 and mark=="R" and step in [2,4]: return destination(b,"B" if step==2 else "C")
	if route==35 and step==score.size()-1: return destination(b,score[0][0])
	return destination(b,score[step][0])

func aim(b)->Vector3:
	if index>=score.size(): return b.finish
	var p:=anchor(b,index)
	if transit(): return p
	var raw:String=score[index][1]
	var r:=minf(b.radius,3.55)
	match route:
		11:
			if index in [1,2,3]:
				var angle:float=-PI*.5+(index-1+minf(1.,trail+.19))*PI*.5
				return b.centre+Vector3(cos(angle),0,sin(angle))*r
		14:
			if index>0 and raw=="M": return anchor(b,index-1).lerp(p,trail)
		15,33:
			if raw=="R": return p
			if index>0: return anchor(b,index-1).lerp(p,minf(1.,trail+.52/maxf(.1,anchor(b,index-1).distance_to(p))))
		17:
			if raw!="G" and not phase: return p.lerp(b.centre,.48)
		21:
			if index>0: return anchor(b,index-1).lerp(p,trail)
		23:
			if raw=="M": return p.lerp(b.centre,.28+.26*sin(age*1.9))
		25:
			if raw=="G" and mark!="": return p+Vector3.RIGHT*(.7 if (mark=="R")==(index==1) else -.7)
		27:
			if raw=="M": return b.centre+Vector3.RIGHT*sin(age*(1. if not index else -1.35))*r*.58
		29:
			if index==0: return b.centre+Vector3.RIGHT*sin(age)*r*.58
		32:
			if score[index][0]=="T": return p
			if raw=="M": return p.lerp(b.centre,.5+.46*sin(age*1.5))
	if raw=="M":
		var sign_x:=signf(b.centre.x-p.x)
		var sign_z:=signf(b.centre.z-p.z)
		p+=Vector3(cos(age*1.35)+sign_x,0,sin(age*1.35)+sign_z)*.93
	return p

func finish_step()->bool:
	index+=1
	reset_step()
	return true

func held(ok:bool,dt:float,need:float)->bool:
	hold=hold+dt if ok else 0.
	return hold>=need

# Use the actual path swept by the player. A jump to the end cannot draw a line.
func trace(b,pos:Vector3,draw:bool)->bool:
	if index==0: return draw and pos.distance_to(anchor(b,0))<.5
	var start:=anchor(b,index-1)
	var end:=anchor(b,index)
	var length:=start.distance_to(end)
	var along:=clampf((pos-start).dot(start.direction_to(end))/length,0.,1.)
	if draw and pos.distance_to(start.lerp(end,along))<.56 and absf(along-trail)*length<.98:
		trail=maxf(along,trail)
	return trail>=1.-.33/length

func advance(b,w,dt:float,hands:Array,speed:float)->bool:
	if index>=score.size() or dt<=0 or not is_finite(dt): return false
	dt=minf(dt,.1)
	age+=dt
	var distance:float=w.pos.distance_to(aim(b))
	var near:=distance<.76
	var still:=speed<.17
	var valid:bool=hands.size()>=2 and hands[0] is Vector3 and hands[1] is Vector3 and hands[0].is_finite() and hands[1].is_finite()
	var pose:=""
	if valid:
		var left:bool=hands[0].y-w.lift>1.3
		var right:bool=hands[1].y-w.lift>1.3
		pose=("B" if right else "L") if left else ("R" if right else "D")
	var changed:=pose!="" and pose!=previous_pose
	if valid: previous_pose=pose
	var raw:String=score[index][1]
	if transit():
		if distance<.48: return finish_step()
		return false
	green=fmod(age,1.8)>.74 if route==20 else fmod(age,2.4)>.95
	var c:=cue()
	var ready:=pose==c
	if c=="?" and route!=28:
		if pose!=latched: hold=0.
		latched=pose
		ready=pose in ["L","R"]
		if near and ready: mark=pose
	var need:=.28
	match c:
		"G": ready=distance<.48; need=0.
		"M": ready=true; need=0.
		"S": ready=still; need=.8
		"W": ready=green and still
		"Q": ready=still and b.alert<=0.; need=.62
	# Each rule replaces a condition at existing pads. No extra rooms or rewards.
	match route:
		8: # Latch the two halves before lifting the greenhouse roof.
			if index<2 and not phase and held(near and pose=="D",dt,.16):
				phase=1; hold=0.
			if index<2 and (not phase or c=="D"): return false
		9: # Catch the seed on the descent, then plant low.
			if raw=="M": ready=ready and sin(age*1.35)<0.; need=.12
		10: # Lift loses height if either hand drops.
			if raw=="B":
				if near and pose=="D": phase=1
				charge=clampf(charge+dt*(.9 if near and phase and pose=="B" else -.53),0.,1.)
				if charge>=1.: return finish_step()
				return false
		11: # Roll the carousel around the hub. Skipping a quadrant stalls it.
			if index in [1,2,3]:
				var v:Vector3=w.pos-b.centre
				var angle:=angle_difference(-PI*.5+(index-1)*PI*.5,atan2(v.z,v.x))
				if ready and absf(v.length()-minf(b.radius,3.55))<.77 and absf(angle-trail*PI*.5)<.59:
					trail=maxf(trail,angle/(PI*.5))
				if trail>.91: return finish_step()
				return false
		12: # Balance the residual load, then let the scale settle.
			if index==4:
				if not phase: charge=.6; phase=1
				if near and valid:
					charge=clampf(charge+dt*(1. if pose=="L" else -1. if pose=="R" else 0.),-1.,1.)
				ready=valid and still and pose in ["B","D"] and absf(charge)<=.12
				need=.48
		13: # Read the real sweeping searchlight, not a second timer.
			green=absf(w.pos.x-b.scan_x)>.72
			ready=green and still and b.alert<=0.
			need=.42
		14: # Escort halts if its guide walks off.
			if index>0 and raw=="M":
				if near: trail=minf(1.,trail+dt*1.4/maxf(.1,anchor(b,index-1).distance_to(anchor(b,index))))
				ready=trail>=1. and near
		15: # Continuous zigzag between lightning conductors.
			if raw=="G":
				if trace(b,w.pos,true): return finish_step()
				return false
		16: # Quiet each shelf by damping wrist movement.
			if raw=="S":
				var y:=Vector2(hands[0].y,hands[1].y) if valid else Vector2.ZERO
				ready=pose=="D" and still and y.distance_to(stable)<.055
				stable=y; need=.68
		17: # Cross the pressure strip before stamping the outer pad.
			if raw!="G" and not phase:
				if distance<.41: phase=1
				return false
		18: # Build pressure below, release it above.
			if raw=="B":
				if not phase:
					charge=clampf(charge+dt*(1.35 if near and pose=="B" else -2.),0.,1.)
					if charge>=1.: phase=1
					return false
				charge=maxf(0.,charge-dt*.72)
				if charge<=0. or not near:
					phase=0
					charge=0.
					hold=0.
					return false
				need=.14
		19: # Capture charge only when the drifting spark is closest to the ground wire.
			if raw=="M":
				var from_centre:Vector3=aim(b)-b.centre
				var velocity:=Vector3(-sin(age*1.35),0.,cos(age*1.35))
				ready=ready and from_centre.dot(velocity)<0.
				need=.11
			elif index==score.size()-1: ready=ready and still and b.alert<=0.
		20: # The baton must enter the pose on the beat, not wait in it.
			if not green:
				phase=int(near and pose==c)
				latched=""
			if green and near and phase and changed and pose==raw: latched=pose
			if not valid or not near: phase=0
			if not phase or pose!=raw: latched=""
			ready=green and latched==raw and pose==raw
			need=.16
		21: # Low hands move the shadow. High hands freeze it.
			if index>0 and near and pose=="D" and b.alert<=0.:
				trail=minf(1.,trail+dt*1.14/maxf(.1,anchor(b,index-1).distance_to(anchor(b,index))))
			ready=ready and (index==0 or trail>=1.) and b.alert<=0.
		22: # Silence one bank at a time; the balcony needs a sustained hush.
			ready=ready and not b.alert and still
			if raw=="S": need=1.35 if w.hunter.heard else .63
			else: ready=ready and (not w.hunter.heard or age>2.)
		23: # The double swaps hands on its return swing.
			if raw=="M": ready=ready and distance<.55 and still; need=.34
		24: # Pull the fly ropes hand over hand in two strokes.
			if raw!="S":
				if not held(near and ready,dt,.17): return false
				phase+=1; hold=0.
				if phase==4: return finish_step()
				return false
		26: # Slow inhale, slower exhale. Rushing discards only this breath.
			ready=ready and still
			need=.76 if index%2==0 else 1.24
		27: # Lock the two oscillating hands inside the hub.
			if raw=="M":
				ready=ready and w.pos.distance_to(b.centre)<.81 and aim(b).distance_to(b.centre)<.69
				need=.13
		28: # Replay the player's own three choices in reverse.
			if not near or not valid: latched=""; hold=0.; return false
			if not phase:
				if pose=="D": phase=1
				elif age>1.5: locked=true
				return false
			if pose not in ["L","R"]: hold=0.; return false
			if latched!=pose: latched=pose; hold=0.
			if index>=3 and pose!=c: locked=true; phase=0; hold=0.; return false
			if held(true,dt,.27):
				if index<3: memory.append(pose)
				return finish_step()
			return false
		29: # Freeze the moving second in reach; moving restarts it.
			if index==0:
				if near and pose=="D" and still: age-=dt
				ready=ready and still; need=.71
		30: # Each magnet requires a deliberate polarity reversal.
			if not phase:
				if held(near and ready,dt,.18): phase=1; hold=0.
				return false
		31: # Root growth stores partial progress between watering pulses.
			if raw=="M":
				if not near or not valid: phase=0; return false
				if pose=="D": phase=1
				if phase and pose=="B": charge+=.34; phase=0
				if charge>=1.: return finish_step()
				return false
		32: # Board a moving car, wait for the next platform, disembark on the upper deck.
			if raw=="W": green=fmod(age,3.)>1.82; ready=green and still
			elif score[index][0]=="T": ready=still; need=.75
			else: ready=distance<.52 and speed<1.2
		33: # Change drawing hands on the closing edge.
			if trace(b,w.pos,ready): return finish_step()
			return false
		34: # Remember the mask held at the opposite wing.
			if index>0: ready=ready and still
		35: # Close the loop by returning to the original anchor and stopping the clock.
			if index==score.size()-1: ready=ready and still and green; need=.51
	if near and ready and (need==0. or held(true,dt,need)): return finish_step()
	if not near or not ready: hold=0.
	return false
