extends RefCounted

# Optional bonus on the second leg. A missed window still permits delivery.
const EXTRA=["Tow • grip, keep straight|Hol • chwyć i utrzymaj kurs","Echo • reverse the arrow|Echo • odwróć strzałkę","Bridge • lay 3 boards|Most • połóż 3 deski"]
var n=0
var earned=0
var hold=0.
var wrong=0
var broken=false
var side=0
var buoy
var start=Vector3.ZERO
var delta=Vector3.ZERO
func launch(a,v):
	n=v.id
	start=v.pos
	delta=v.goal-start
	buoy=a.island.shape(v.land,start+Vector3.UP*.43,Vector3(.51,.68,.51),"f9ad58","gem")
func update(dt,at,p,hit,valid):
	if broken or earned==3 or delta.length()<.05: return
	var t=(at-start).dot(delta)/delta.length_squared()
	var target=.2+earned*.3
	var lateral=(at-start).dot(Vector3.UP.cross(delta.normalized()))
	if t>target+.14: broken=true
	side=1+((n+earned)%2)
	if not valid or absf(t-target)>.12:
		hold=0.
		return
	match n%3:
		0:
			hold=hold+dt if p&3 and absf(lateral)<2. else 0.
			if hold<.3: return
		1:
			if hit==0: return
			if hit!=3-side:
				wrong+=1
				if wrong>=2: broken=true
				return
		2:
			if hit!=4: return
			if absf(lateral)>1.25:
				broken=true
				return
	hold=0.
	earned+=1
func show(a,v,p,hit,valid,dt):
	var old=earned
	update(dt,v.pos,p,hit,valid)
	if old!=earned:
		a.sound.ring(1,v.pos)
		if n%3==2: a.island.shape(v.land,v.pos+Vector3.UP*.11,Vector3(1.7,.06,2.1),"cb985f")
	if broken or earned==3:
		buoy.hide()
		return "☆ "+str(earned)+"/3"
	var point=start+delta*(.2+earned*.3)
	buoy.position=(v.pos-delta.normalized()*1.3 if n%3==0 and p&3 else point)+Vector3.UP*.43
	return a.waves.localize(EXTRA[n%3])+[""," ←" if side==1 else " →"," A"][n%3]+" %dm %d/3"%[point.distance_to(v.pos),earned]
