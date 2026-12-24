extends RefCounted
# Optional passage chosen from unoccupied cells. Its gate never traps a visitor.
var origin:=Vector3.ZERO
var side:=Vector3.ZERO
var gate:Node3D
var rune:Node3D
var prize:Node3D
var opened:=false
var collected:=false
var charge:=0.
var echo
var since:=-1.
var signal_id:=-1
var mimic_at:=Vector3.ZERO
var sign_pos:=Vector3.ZERO

# Keep the entire tunnel (including the posts and back wall) off the
# open plaza and both elevated lanes, even before the plaza is active.
static func overlaps(walk,start:Vector3,normal:Vector3)->bool:
	var b=walk.basin
	if not b: return false
	for k in range(13,52,2):
		var p:=start+normal*(k*.1)
		if p.x>=b.low.x-1.1 and p.x<=b.high.x+1.1 and p.z>=b.low.z-1.1 and p.z<=b.high.z+1.1: return true
		if b.gallery.contains(p,1.1): return true
	return false

static func candidates(walk)->Array:
	var choices:=[]
	for i in range(3,walk.points.size()-2):
		var origin_point:Vector3=walk.points[i]
		var along:Vector3=(origin_point-walk.points[i-1]).normalized()
		for normal in [along.cross(Vector3.UP),Vector3.UP.cross(along)]:
			var dest:Vector3=origin_point+normal*4.
			if dest.z> -7. or walk.near_path(dest,3.8): continue
			if walk.near_path(dest+normal,3.): continue
			if overlaps(walk,origin_point,normal): continue
			choices.append([origin_point,normal])
	return choices

func build(w,walk,seed_value:int,crew,found:bool):
	var choices:=candidates(walk)
	if choices.is_empty(): return
	var choice:Array=choices[posmod(seed_value,choices.size())]
	origin=choice[0]
	side=choice[1]
	var shell:=Node3D.new()
	w.add_child(shell)
	shell.position=origin
	shell.rotation.y=atan2(-side.x,-side.z)
	var ink=w.ink
	var tint:String=["227778","764173","8d5427"][walk.stage_id%3]
	for i in 12:
		ink.shape(shell,Vector3(0,-.116,-1.34-i*.315),Vector3(1.76,.21,.30),tint if i%2 else "18213c")
	for i in 4:
		for s in [-1,1]:
			ink.shape(shell,Vector3(s*.94,1.26,-1.38-i*1.12),Vector3(.099,2.52,.11),"c57947")
		ink.shape(shell,Vector3(0,2.51,-1.38-i*1.12),Vector3(1.96,.14,.12),"37eed1")
	ink.shape(shell,Vector3(0,1.28,-4.95),Vector3(2.,2.65,.17),"18213c")
	ink.combine(shell,"whisper"+str(walk.stage_id%3))
	gate=ink.shape(w,shell.position+side*1.4+Vector3.UP*1.25,Vector3(1.77,2.5,.1),"292641")
	gate.rotation.y=shell.rotation.y
	sign_pos=origin+side*1.19+Vector3.UP*1.19
	rune=ink.shape(w,sign_pos,Vector3.ONE*.32,"ce9bff","gem")
	prize=ink.shape(w,origin+side*4.+Vector3.UP*1.18,Vector3(.45,.65,.45),"ffbf57","gem")
	echo=crew.model(5,false)
	echo.root.reparent(w,false)
	echo.tag.hide()
	echo.root.hide()
	for i in 2:
		echo.palms[i].position=Vector3((2*i-1)*.52,.68+i*.80,-.31)
		crew.solve_arm(echo,i)
	collected=found
	prize.visible=not found

func allows(p:Vector3)->bool:
	if not opened: return false
	var along:=(p-origin).dot(side)
	return along>=0 and along<4.64 and absf((p-origin).dot(side.cross(Vector3.UP)))<.78

func tick(app,dt:float,hands:Array):
	if not gate: return
	var w=app.walk
	var quiet:bool=app.setting("quiet_effects")
	var near:=false
	for hand in hands:
		if hand is Vector3 and (w.pos+hand).distance_to(sign_pos)<.41: near=true
	if not opened:
		charge=charge+dt if near else 0.
		rune.scale=Vector3.ONE*(1.+minf(.5,charge))
		if charge>=.48:
			gate.hide()
			rune.hide()
			opened=true
			app.sound.ring(3,origin)
			app.notice("Przejście otwarte","Passage open")
	elif not collected:
		for hand in hands:
			if hand is Vector3 and (w.pos+hand).distance_to(prize.position)<.44:
				collected=true
				prize.hide()
				app.journal.mark("whisper"+str(w.stage_id))
				w.shield=maxf(5.,w.shield)
				app.sound.ring(4,w.pos)
				app.notice("Odłamek ciszy • osłona","Silence shard • shield")
				break
	if w.hunter.total!=signal_id:
		signal_id=w.hunter.total
		if signal_id>0 and signal_id%2==1:
			mimic_at=w.target()
			if mimic_at.distance_to(w.pos)<2.5: mimic_at=w.points[clampi(w.goal+1,0,w.points.size()-1)]
			since=w.time
	var dist:=mimic_at.distance_to(w.pos)
	echo.root.visible=not quiet and since>=0 and w.time-since<2.8 and dist>2. and dist<9.
	if echo.root.visible:
		echo.root.position=mimic_at
		echo.root.rotation.y=atan2(mimic_at.x-w.pos.x,mimic_at.z-w.pos.z)
		echo.head.rotation.z=.19*sin((w.time-since)*3.)
		echo.palms[1].position.x=.58+.16*sin((w.time-since)*6.)
		app.crew.solve_arm(echo,1)
