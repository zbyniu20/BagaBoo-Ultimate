extends RefCounted
# Local coordinates: the player approaches from +Z. Touch, withdraw and
# touch again. The corresponding trigger is the short-reach alternative.
const Words=preload("res://scripts/crossing_words.gd")
const ARROW:=["←","→"]
const GOLD:="ffbf57"
const CYAN:="37eed1"
const RED:="ff6162"
var id:int
var leg:int
var roll:int
var origin:Vector3
var right:Vector3
var age:=0.
var held:=0.
var last:=-1
var phase:=0
var value:=0
var side:=0
var clock:=0.
var progress:=0.
var errors:=0
var penalty:=0.
var solved:=false
var active:=false
var active_before:=false
var cue:=""

var remote:=-1
var root:Node3D
var ink
var plates:=[]
var lamps:=[]
var beam:Node3D
var figure:Node3D
var hazard:Node3D
var panel:Label3D
var gate:Node3D
var target:Node3D
var pattern:=[]
var gentle:=false

func _init(kind:int,step:int,n:int,p:Vector3,forward:Vector3):
	id=kind
	leg=step
	roll=posmod(n+id*71+step*17,65521)
	origin=p
	right=forward.cross(Vector3.UP).normalized()
	side=roll%2
	pattern=[side,(roll/2)%2,1-side,(roll/4)%2]
	restart()

func restart():
	carrier=-1
	prev_foot=-1
	last=-1
	phase=0
	progress=0.
	clock=0.
	held=0.
	value=0
	match id:
		1,11,18,34: value=(1+leg)*(2*side-1)
		4: value=2+side
		40: value=1+2*side
		7,20: value=side
		15: value=1<<side
		19: value=3
		23: value=2
		27: value=4+leg
		33: value=5+leg

func build(w):
	ink=w.ink
	root=Node3D.new()
	w.add_child(root)
	root.transform=Transform3D(Basis(right,Vector3.UP,right.cross(Vector3.UP)),origin)
	beam=ink.shape(root,Vector3(0,.84,-.36),Vector3(1.69,.06,.24),"b97953")
	figure=Node3D.new()
	root.add_child(figure)
	ink.shape(figure,Vector3.ZERO,Vector3(.21,.32,.2),CYAN,"gem")
	ink.shape(figure,Vector3.UP*.2,Vector3.ONE*.15,"fff6ac","gem")
	hazard=Node3D.new()
	root.add_child(hazard)
	ink.shape(hazard,Vector3.ZERO,Vector3(.34,.46,.27),"1d1736","gem")
	for s in [-1,1]:
		ink.shape(hazard,Vector3(.06*s,.05,.13),Vector3.ONE*.051,RED,"gem")
		ink.shape(hazard,Vector3(.11*s,.25,0),Vector3(.09,.26,.12),RED,"roof")
	gate=ink.shape(root,Vector3(0,2.24,-.52),Vector3(2,.12,.17),"526591")
	target=ink.shape(root,Vector3(0,.1,-.38),Vector3(1.7,.1,.56),"367999")
	art()
	panel=Label3D.new()
	root.add_child(panel)
	panel.position=Vector3(0,1.78,-.51)
	panel.font_size=50
	panel.pixel_size=.0026
	panel.outline_size=12
	panel.modulate=Color("fff6ac")
	panel.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	display()

func dispose():
	if is_instance_valid(root): root.free()

func pad(i:int)->Vector3:
	return origin+right*(.39*(2*i-1))+Vector3.UP*1.08

func pick(pos:Vector3,palms:Array)->int:
	var button:=remote
	remote=-1
	if pos.distance_to(origin)>1.42: return -1
	if button>=0: return button
	for i in 2:
		for hand in palms:
			if hand is Vector3 and (pos+hand).distance_to(pad(i))<(.235 if last==i else .177): return i
	return -1

func miss():
	errors+=1
	penalty=.65
	restart()

func hit(key:int,expected:int,total:=1):
	if key<0: return
	if key!=expected:
		miss()
		return
	phase+=1
	solved=phase>=total

func progress_bar(v:float)->String:
	var n:=clampi(roundi(v*6.),0,6)
	return "■".repeat(n)+"·".repeat(6-n)

func beat()->float:
	return fmod(clock,3.)/3.

func update(dt:float,pos:Vector3,palms:Array,grips:=[0.,0.])->bool:
	if solved: return true
	active=pos.distance_to(origin)<=1.42
	if not active:
		if active_before and not solved: restart()
		active_before=false
		carrier=-1
		if root and not panel.visible:
			panel.text=hint()
			panel.show()
		last=-1
		held=0.
		remote=-1
		return false
	active_before=true
	age+=dt
	penalty=maxf(0.,penalty-dt)
	var down:=pick(pos,palms)
	var key:=down if down!=last else -1
	if id==1 and (carrier>=0 or maxf(grips[0],grips[1])>.55):
		key=ballast(pos,palms,grips)
	if down!=last: held=0.
	last=down
	if penalty<=0.:
		clock+=dt
		if down>=0: held+=dt
		if id in [16,35,38,40] and down<0 and palms[0]==null and palms[1]==null:
			# A tracking outage is not a deliberate release.
			if phase: restart()
			display()
			return false
		rule(key,down,dt,pos)
	display()
	return solved

func rule(k:int,down:int,dt:float,pos:Vector3):
	var n:=leg+2
	var wave:=beat()
	var lit:=wave>.36 and wave<.74
	var arrow:String=ARROW[side]
	var lane:=(pos-origin).dot(right)
	var foot:=int(lane>0.) if absf(lane)>.23 else -1
	var sign_k:=2*k-1
	var other:=1-side
	var seq:=""
	if id in [17,28]:
		for j in n: seq+=ARROW[pattern[j]]

	match id:
		1: # Move the ballast, then the cart must cross without tipping.
			if k>=0: value+=sign_k
			cue="−   %d   +"%value
			if absi(value)>3: miss()
			elif value==0 and carrier<0:
				progress+=dt
				if progress>=.9: solved=true
			else: progress=0.
		2: # Unlock the remote bolt before crossing to the other lane.
			cue=arrow+"   →   "+ARROW[other] if not phase else "▲ "+ARROW[other]
			if not phase: hit(k,side,2)
			elif foot==other and down<0: solved=true
		3: # Do not transmit until the listening window closes.
			cue=("×   " if not lit else "♫   ")+ARROW[pattern[phase]]
			if k>=0:
				if not lit: miss()
				else: hit(k,pattern[phase],n)
		4: # Ground the charge with unequal sinks. Overshoot trips a fuse.
			cue="−1   ⚡ %d   −2"%value
			if k>=0:
				value-=k+1
				if value<0: miss()
				elif not value: solved=true
		5: # Follow a root pair below ground, counting crossovers.
			var twists:=1+roll%3
			cue=arrow+"   "+"× ".repeat(twists)+"   ?"
			hit(k,(side+twists)%2)
		6: # Drop the fruit into a passing jaw only when the teeth retract.
			var open:=wave>.15 and wave<.82
			cue=("∪  " if open else "▲  ")+ARROW[int(wave>.5)]
			if k>=0:
				if open: hit(k,int(wave>.5))
				else: miss()
		7: # Weave a continuous seam. Losing contact between sides is allowed briefly.
			cue=ARROW[value]+"   "+progress_bar(float(phase)/(n+1))
			if phase and clock>1.8: miss()
			elif k>=0:
				hit(k,value,n+1)
				if not penalty:
					value=1-value
					clock=0.
		8: # Patrol follows the noisy pane. Escort the seedling on the quiet strip.
			cue="♫ "+arrow if not phase else "▲ "+ARROW[other]+"   "+progress_bar(progress)
			if not phase: hit(k,side,2)
			elif progress>=.45:
				cue="▲ "+ARROW[other]+"   ◆ "+ARROW[other]+"  "+progress_bar(progress)
			if not phase: return
			if k==side: clock=0.
			elif foot==other and (progress<.45 or down==other):
				progress+=dt*.84
				solved=progress>=1.
			elif foot==side and down<0 and clock>3.: miss()
		9: # Catch the falling crop in the correct basket, then empty it.
			cue=(arrow+" ↓" if not phase else "↑ "+ARROW[other])+"  "+progress_bar(wave)
			if k>=0:
				if not phase and wave<.55: miss()
				else: hit(k,side if not phase else other,2)
		10: # Two locks interlock, opening one changes the other.
			cue="+1   %d / %d   ×2    %s"%[value,3+leg,"✓" if phase else "×2 ?"]
			if k>=0:
				value=value+1 if k==0 else value*2
				if value>3+leg or not value: miss()
				elif k: phase=1
				if value==3+leg:
					if phase: solved=true
					else: miss()
		11: # Arrest angular motion, then apply the brake at the index.
			cue="↶   %d   ↷"%value if value else "■   "+("✓" if lit else "…")
			if k>=0:
				if not value:
					if lit: solved=true
					else: miss()
				else:
					value+=sign_k
					if absi(value)>3: miss()
		12: # Make exact change with a fixed number of coins.
			var due:=n+1+side
			cue="1   %d/%d   2    ●%d"%[value,due,n-phase]
			if k>=0:
				value+=k+1
				phase+=1
				if phase==n:
					if value==due: solved=true
					else: miss()
		13: # Cast a shadow, step into it only once the light passes.
			cue="☼ "+ARROW[int(wave>.5)]+"   ▲ "+ARROW[int(wave<=.5)]
			if foot>=0 and foot==int(wave<=.5) and down==foot: progress+=dt
			else: progress=0.
			solved=progress>.55
		14: # Decoy arms the cage. A closing jaw only catches a creature inside.
			cue="♫ "+arrow if not phase else "▲ "+ARROW[other]+"   ▥ "+ARROW[other]+"   "+("✓" if lit else "…")
			if not phase:
				hit(k,side,2)
				if phase: clock=0.
			elif k>=0:
				if lit and foot==other: hit(k,other,2)
				else: miss()
		15: # Left flips both relays, right flips just the right relay.
			cue="↔   "+("●" if value&1 else "○")+("●" if value&2 else "○")+"   →   ●●"
			if value==3:
				cue="●●   ▲ "+arrow+"   ■"
				if down<0 and foot==side:
					progress+=dt
					solved=progress>.36
				else: progress=0.
			elif k>=0: value^=3 if not k else 2
		16: # Set the book down and stay silent until the page dries.
			cue=arrow+"   ■   "+progress_bar(progress)
			if not phase: hit(k,side,2)
			elif k>=0 or pos.distance_to(rest)>.09: miss()
			elif down<0:
				progress+=dt*.66
				solved=progress>=1.
			if phase and k>=0: rest=pos
		17: # Walk the footprints, touch only the last stamp.
			cue="▲ "+seq+"  "+str(phase)+"/"+str(n) if phase<n else "◆ "+ARROW[pattern[n-1]]
			if phase==n: hit(k,pattern[n-1],n+1)
			elif foot>=0 and prev_foot<0:
				if foot==pattern[phase]: phase+=1
				else: miss()
		18: # Updraft: pressure drifts away unless vented, then launch.
			if phase==0:
				cue="↓  %d  ↑"%value
				if k>=0:
					value+=sign_k
					if absi(value)>3: miss()
					elif not value:
						phase=1
						clock=0.
			else:
				cue="↑  "+progress_bar(wave)
				if k>=0:
					if wave>.72 and k==1: solved=true
					else: miss()
		19: # Drain the shelter first. During transit the rising water needs pumping.
			cue="−   ≈ %d   +    "%value+progress_bar(progress)
			if k>=0: value+=sign_k
			if value<0 or value>3: miss()
			elif value in [1,2]:
				progress+=dt*.48
				if int(progress*3)>phase:
					value+=1
					phase+=1
				solved=progress>=1.
		20: # Rehearse a pose, change the leading hand on the curtain.
			cue=ARROW[value]+" "+("↓" if not phase else "↑")
			if not phase:
				if k==other: miss()
				elif down==side and held>.46:
					phase=1
					value=other
			elif down==other and held>.46: solved=true
		21: # Slip past a vibrating floor by stopping on its safe half.
			cue="▲ "+arrow+"   "+("×" if not lit else "✓")
			if foot==side and lit:
				if pos.distance_to(rest)<.06: progress+=dt
				else:
					rest=pos
					progress=0.
				if progress>.42: solved=true
			else: progress=0.
			if k>=0: miss()
		22: # A duplicate has the only armband that contradicts both witnesses.
			var code:=2+roll%5
			cue="%d = %d   /   %d  %d   ≠ ?"%[code,code,code+1-side,code+side]
			if k>=0 and k!=side:
				side=other
				miss()
			else: hit(k,side)
		23: # Pursuit. Cut off the fleeing copy instead of following behind it.
			var dir:=int(wave<.5)
			cue="● "+ARROW[dir]+"   "+str(value)
			if k>=0:
				if k!=dir or wave<.08 or wave>.92: miss()
				else:
					value-=1
					solved=not value
					clock=1.5 if dir else 0.
		24: # Raise both puppets then send the requested one offstage.
			cue="← + →" if phase<2 else "× "+arrow
			if k>=0:
				if phase==0:
					value=k
					phase=1
				elif phase==1: hit(k,1-value,3)
				else: hit(k,side,3)
		25: # Scan each rail until the concealed live cable is revealed.
			cue="?" if not phase else "⚡ "+ARROW[value]+"   × ?"
			if k>=0:
				if not phase:
					phase=1
					value=side
				else: hit(k,other,2)
		26: # Breathe in and out at opposing ends, fully releasing between breaths.
			cue=ARROW[phase%2]+"   "+progress_bar(held/.52)
			if progress>0.:
				cue="○  "+progress_bar(1.-progress/.38)
				if down<0: progress=maxf(0.,progress-dt)
				elif k>=0: miss()
			elif k>=0 and k!=phase%2: miss()
			elif down==phase%2 and held>.52:
				phase+=1
				solved=phase==n
				progress=.38
		27: # Stop broken hands at zero. Gear alternates between 1 and 2.
			var gear:=1+phase%2
			cue="−%d    %d    +%d"%[gear,value,gear]
			if k>=0:
				value+=gear*sign_k
				phase+=1
				if value<0 or value>8: miss()
				elif not value: solved=true
		28: # A single gap appears. Supply only the missing movement.
			var missing:=roll%n
			cue=seq if clock<2. else seq.substr(0,missing)+"?"+seq.substr(missing+1)
			if k>=0:
				if clock<2.: miss()
				else: hit(k,pattern[missing])
		29: # Read the keeper: echo, counter, finally block its lunge.
			var pose:int=pattern[phase]
			cue=["= ","≠ ","■ "][phase]+ARROW[pose]+("   ✓" if lit else "   …")
			if k>=0:
				if phase==2 and not lit: miss()
				else: hit(k,1-pose if phase==1 else pose,3)
		30: # Recognise the changed exit between consecutive corridor views.
			var base:=roll%7+1
			cue="%d  %d"%[base,base+1] if clock<1.6 else "%d  %d   ?"%[base+1-side,base+1+side]
			if k>=0:
				if clock<1.6: miss()
				else: hit(k,side)
		31: # Burrowing worm follows repeated knocks. Bait twice, retreat across.
			cue="♫ "+arrow+" ×"+str(2-phase) if phase<2 else "▲ "+ARROW[other]
			if phase<2: hit(k,side,3)
			elif foot==other:
				cue="▲ "+ARROW[other]+"   × "+ARROW[side]
				if k>=0: hit(k,side,3)
			elif k>=0: miss()
		32: # Choose a switch, watch the car pass it, punch the matching ticket.
			cue="↔" if not phase else ARROW[value]+"   "+("✓" if lit else "…")
			if k>=0:
				if not phase:
					phase=1
					value=k
					clock=0.
				elif not lit: miss()
				else: hit(k,value,2)
		33: # Etch a blank sheet with a limited ink supply. No two wide strokes.
			cue="−1  %d  −2   "%value+("× →" if phase else "✓ →")
			if k>=0:
				value-=k+1
				if value<0 or value==1 or (phase and k) or (value==0 and not k): miss()
				else:
					phase=k
					solved=not value
		34: # Hang costumes on opposite pans. Heavy ones reverse the balance.
			cue="↔   %d    ±%d"%[value,2 if phase%2 else 1]
			if k>=0:
				value+=sign_k*(2 if phase%2 else 1)
				phase+=1
				if absi(value)>3: miss()
				elif not value: solved=true
		35: # Wind the clock, then release when both hands overlap.
			cue="↶ "+progress_bar(held/.6) if not phase else "○   "+("✓" if lit else "…")
			if not phase and down==side and held>.6:
				phase=1
				clock=0.
			if not phase: cue=arrow+" "+cue
			elif down<0:
				if lit: solved=true
				else: miss()
		36: # Sort the weight on the conveyor; reject the overloaded case.
			var weight:=1+(roll+phase*3)%5
			cue="≤3  |  >3   ◆%d"%weight
			hit(k,int(weight>3),3)
		37: # The floodlights fire together after a delayed pass.
			cue=arrow if not phase else ("♫ "+ARROW[other]+" "+("✓" if clock>=1.5 else "…") if phase==1 else "↶ "+arrow)
			if not phase:
				hit(k,side,3)
				if phase: clock=0.
			elif phase==2: hit(k,side,3)
			elif k>=0:
				if clock<1.5 or clock>3.: miss()
				else: hit(k,other,3)
			elif clock>3.: miss()
		38: # Compression and release across two heartbeats.
			cue="♥ "+("↓" if not phase%2 else "↑")+" "+progress_bar(progress)
			if not phase%2:
				if down>=0:
					progress+=dt
					if progress>.42: phase+=1
				else: progress=0.
			elif down<0:
				progress=0.
				phase+=1
				solved=phase==4
			elif held>1.6: miss()
		39: # Keep a way out while closing the approaching shutters.
			var exit_side:=side if phase!=1 else other
			cue="× ?    ↑ "+ARROW[exit_side]
			hit(k,1-exit_side,3)
		40: # Fill both tanks equally, then step away from the pumps.
			cue="%d ≈ %d"%[value,4-value]
			if k>=0: value+=sign_k
			if value<0 or value>4: miss()
			elif value==2 and down<0 and pos.distance_to(origin)>.85: solved=true
		41: # Stamp each unmarked letter once. Already stamped mail passes untouched.
			var stamped:=phase==side+1
			cue=("✓" if stamped else "□")+"   "+ARROW[pattern[phase]]+"   "+progress_bar(wave)
			if stamped:
				if k>=0: miss()
				elif clock>=1.25:
					phase+=1
					clock=0.
			elif k>=0:
				hit(k,pattern[phase],4)
				clock=0.
		42: # Stoke then quench before the needle drops.
			progress=maxf(0.,progress-dt*.17)
			cue="↑   "+progress_bar(progress)+"   ↓  "+("✓" if progress>=.62 else "…")
			if k==0: progress+=.39
			if progress>1.: miss()
			elif k==1:
				if progress<.62: miss()
				else: solved=true
		43: # A rest is part of the score. No need for audio.
			cue=arrow+"  ·  "+ARROW[other]+"   "+("…" if phase==1 else "♫")
			if phase==1:
				if k>=0: miss()
				elif clock>1.: phase=2
			elif k>=0:
				hit(k,side if not phase else other,3)
				clock=0.
		44: # Stabilise a pair of rolling figures on opposite decks.
			cue="▲ "+arrow+"   ◆ "+ARROW[other]
			if foot==side and down==other:
				progress+=dt
				solved=progress>.48
			else: progress=0.
		45: # Trace, invert and cut the live carrier while it is dark.
			cue=arrow if not phase else ("≠ "+arrow if phase==1 else "× "+("…" if lit else "✓"))
			if phase==2 and k>=0 and lit: miss()
			elif phase==2 and k>=0: solved=true
			else: hit(k,side if not phase else other,3)
	prev_foot=foot

var rest:=Vector3.ZERO
var prev_foot:=-1

func controls(app,valid:Array):
	remote=-1
	for i in 2:
		if app.xr:
			if valid[i] and app.controllers[i].get_float("trigger")>.65: remote=i
		elif Input.is_key_pressed(KEY_Q if i==0 else KEY_E): remote=i

func hint()->String:
	return Words.t(id)

func display():
	if not is_instance_valid(root): return
	var t:=beat()
	var wave:=sin(t*TAU)
	var tint:=RED if penalty>0 else CYAN if solved else GOLD
	var tilt:=clampf(value*.115,-.4,.4) if id in [1,11,18,34,40] else 0.
	var on_water:=id in [19,40,44]
	var chase:=id in [6,8,13,14,21,23,29,31,37,39,45]
	gate.material_override=ink.paint(tint)
	panel.visible=not active
	if not active:
		panel.text=hint()
		panel.pixel_size=minf(.0026,1.8/maxf(1.,ThemeDB.fallback_font.get_string_size(panel.text,HORIZONTAL_ALIGNMENT_LEFT,-1,50).x))
	panel.modulate=Color(tint)
	for i in 2:
		plates[i].material_override=ink.paint(CYAN if last==i else GOLD)
		lamps[i].material_override=ink.paint(RED if penalty or (chase and (i==side if not phase else i!=side)) else CYAN)
	target.visible=on_water or id in [7,15,27,42]
	target.scale.y=.12+(.18*value if on_water else .48*progress if id==42 else 0.)
	target.position.y=target.scale.y*.5
	beam.rotation.z=tilt
	if id==11: beam.rotation.y=0. if gentle else age*value*.53
	figure.visible=id in [1,2,6,8,9,17,19,22,23,24,30,32,36,41,44]
	var x:=clampf(progress,0.,1.)*1.35-.675
	if id in [2,8,44]: x=(2*side-1)*(-x)
	if id in [6,9,23,32,36]: x=(2*t-1)*.69
	figure.position=Vector3(x,1.04+tilt*x,-.39)
	hazard.visible=chase or id in [22,24]
	hazard.position=Vector3((2*side-1)*.68,1.32,-.4)
	if id==14 and phase: hazard.position.x=(t-.55)*2.5
	if id==23: hazard.position.x=wave*.75
	if id==13: hazard.position.x=.6 if t>.5 else -.6
	if id in [22,24]:
		figure.position.x=-.59
		hazard.position.x=.59
	if id in [8,31] and phase: hazard.position.z=-.85
	animate_props()

# The stage is built in approach coordinates. All static parts in a set
# are batched once. The moving props share the simulation's local axes.
var props:=[]
var rails:=[]
var carriage:Node3D
var weight:Node3D
var carrier:=-1
var source:=-1

func art():
	var set_root:=Node3D.new()
	root.add_child(set_root)
	var navy:="12243a"
	var bone:="ffe1ae"
	var copper:="bc7049"
	var scale_puzzle:=id in [1,11,18,34]
	var clockwork:=id in [3,11,18,26,27,28,29,32,35,37,38,43,45]
	var flood:=id in [19,40,44]
	var lanes:=id in [2,8,13,14,15,17,21,30,31,39,44]
	var theatre:=id in [5,6,7,9,14,20,22,23,24,31]
	var controls:=id in [4,10,12,15,16,25,33,36,41,42]
	var shade:String=["72bdff","6dc59f","ffbf57","ce9bff","ff8099","37eed1"][((id-1)/5)%6]
	for i in 2:
		var s:=2*i-1
		var p:=Vector3(.39*s,1.08,0)
		var vertical:=.12 if controls else .21
		plates.append(ink.shape(root,p,Vector3(.265,vertical,.205),GOLD,"pole" if controls else "box" if scale_puzzle else "gem"))
		ink.shape(set_root,p+Vector3.DOWN*.49,Vector3(.08,.9,.08),copper if theatre else navy,"pole")
		if id in [17,21]: plates[i].hide()
		if lanes:
			for j in 4:
				var lane=ink.shape(root,Vector3(.43*s,.033,1.-j*.43),Vector3(.59,.04,.32),shade)
				rails.append(lane)
		if theatre:
			for j in 3:
				ink.shape(set_root,Vector3(s*(.87+.081*j),1.37,-.67+.1*j),Vector3(.16,2.77-.17*j,.24),"652744" if j!=1 else "963b53","pole")
				ink.shape(set_root,Vector3(s*(.87+.081*j),1.2,-.67+.1*j),Vector3(.17,.085,.25),GOLD,"pole")
		if lanes and not theatre:
			for j in 3:
				ink.shape(set_root,Vector3(s*1.04,1.37,-.5-.55*j),Vector3(.09,2.74,.06),shade)
				ink.shape(set_root,Vector3(s*.82,2.46,-.5-.55*j),Vector3(.67,.07,.07),shade).rotation.z=-s*.85
		if flood:
			ink.shape(set_root,Vector3(.83*s,.85,-.54),Vector3(.17,1.72,.17),"326185","pole")
			for j in 5: ink.shape(set_root,Vector3(.83*s,.6+.22*j,-.54),Vector3(.2,.04,.2),bone,"pole")
			for j in 6:
				var angle:=j*TAU/6.
				ink.shape(set_root,p+Vector3(sin(angle),cos(angle),0)*.157,Vector3(.17,.045,.052),copper).rotation.z=-angle
		if controls:
			ink.shape(set_root,Vector3(s*.39,.86,0),Vector3(.55,.17,.42),navy)
			ink.shape(set_root,Vector3(s*.39,.964,0),Vector3(.33,.04,.27),shade,"pole")
		if scale_puzzle:
			ink.shape(set_root,Vector3(s*.66,.45,-.58),Vector3(.12,.88,.18),copper)
			ink.shape(set_root,Vector3(s*.66,.88,-.58),Vector3(.21,.17,.26),bone)
		lamps.append(ink.shape(root,Vector3(s*.8,1.55,-.56),Vector3(.115,.12,.115),CYAN,"gem"))
	if clockwork:
		for j in 16:
			var a:=j*TAU/16.
			var p:=Vector3(.49*sin(a),1.36+.49*cos(a),-.77)
			ink.shape(set_root,p,Vector3(.17,.07,.1),bone if j%4 else shade).rotation.z=-a
		carriage=Node3D.new()
		root.add_child(carriage)
		carriage.position=Vector3(0,1.36,-.75)
		ink.shape(carriage,Vector3.UP*.2,Vector3(.045,.44,.048),shade)
		ink.shape(carriage,Vector3.ZERO,Vector3.ONE*.12,bone,"gem")
	if id in [5,7,10,12,15,16,25,28,30,33,36,41,42]:
		for i in 6:
			var p:=Vector3((i-2.5)*.216,1.29,-.48)
			ink.shape(set_root,p,Vector3(.205,.27,.15),navy)
			props.append(ink.shape(root,p+Vector3.BACK*.086,Vector3(.14,.16,.03),shade,"box" if id!=5 else "gem"))
	if id in [1,19,32,34,36,44]:
		for s in [-1,1]:
			ink.shape(figure,Vector3(.11*s,-.17,0),Vector3(.09,.1,.16),navy,"pole").rotation.x=PI/2
		ink.shape(figure,Vector3.DOWN*.11,Vector3(.38,.115,.29),copper)
	if id==1:
		weight=ink.shape(root,Vector3.ZERO,Vector3.ONE*.18,shade)
		weight.hide()
	if id==14:
		for s in [-1,1]:
			var jaw:=Node3D.new()
			root.add_child(jaw)
			for j in 3:
				ink.shape(jaw,Vector3(.094*j,.0,0),Vector3(.07,.6,.07),bone,"roof")
			props.append(jaw)
	if not set_root.get_child_count(): set_root.free()
	else: ink.combine(set_root,"crossing-%d"%id)
	beam.visible=scale_puzzle or flood or theatre or id in [32,36]
	gate.visible=theatre or lanes
	if flood: beam.material_override=ink.paint("8e5e48")

func animate_props():
	if carriage: carriage.rotation.z=-beat()*TAU
	for i in rails.size():
		var on:bool=i/4==prev_foot
		rails[i].material_override=ink.paint(CYAN if on else "32557c")
	for i in props.size():
		if id==14:
			props[i].position=Vector3((2*i-1)*(.46 if not phase else .24)-.094,1.31,-.27)
			continue
		var on:=i<absi(value)
		match id:
			5: on=i<1+roll%3
			7,28,36,41: on=i<phase
			15: on=bool(value&(1<<(i/3)))
			16,42: on=i<roundi(progress*6)
			25: on=phase>0 and i/3==side
			30: on=i/3==side and clock>=1.6
		props[i].material_override=ink.paint(CYAN if on else "47536c")
	if id==19:
		beam.position.y=.57+.18*value
		figure.position.y=beam.position.y+.23
		target.scale.y=.48+.18*value
	if id==1 and weight: weight.visible=carrier>=0

# Lift a block off a pan and release above the other. Dropping it in
# the gap or losing tracking restores the previous load, never a free move.
func ballast(pos:Vector3,palms:Array,grips:Array)->int:
	if carrier<0:
		for hand in 2:
			if palms[hand]==null or grips[hand]<.55: continue
			for i in 2:
				if (pos+palms[hand]).distance_to(pad(i))<.2:
					carrier=hand
					source=i
					break
			if carrier>=0: break
	if carrier<0: return -1
	if palms[carrier]==null:
		carrier=-1
		return -1
	var at:Vector3=pos+palms[carrier]
	if weight: weight.global_position=at
	if grips[carrier]>.3: return -1
	carrier=-1
	return 1-source if at.distance_to(pad(1-source))<.22 else -1
