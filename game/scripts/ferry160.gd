extends RefCounted

const DOCK=[Vector3(-12,0,-24),Vector3(-12,0,-72)]
var deck
var hold=0.
var crossing=false
var from=0
var age=0.
var offset=Vector3.ZERO
var reset=false
var duration=12.

func build(w):
	deck=Node3D.new()
	w.add_child(deck)
	deck.position=DOCK[0]
	w.ink.shape(deck,Vector3.DOWN*.29,Vector3(5.8,.61,8.2),"354968")
	for s in [-1,1]:
		w.ink.shape(deck,Vector3(2.64*s,.26,0),Vector3(.34,.58,8.),"eab057")
		w.ink.shape(deck,Vector3(1.42*s,.026,0),Vector3(.09,.022,7.8),"ffeac3")
		for z in [-3.6,3.6]:
			w.ink.shape(deck,Vector3(2.64*s,1.08,z),Vector3(.14,1.99,.14),"384253")
			w.ink.shape(deck,Vector3(2.64*s,2.1,z),Vector3(.25,.36,.25),"5fffc9","pole")
	w.ink.combine(deck,"ferry160")
	for p in DOCK:
		var sign=Label3D.new()
		w.add_child(sign)
		sign.position=p+Vector3(3.,2.8,0)
		sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sign.text="≈  59   ⇄"
		sign.pixel_size=.012
		sign.font_size=68

func near(c):
	return 0 if c.pos.distance_squared_to(DOCK[0])<1.96 else (1 if c.pos.distance_squared_to(DOCK[1])<1.96 else -1)

func available(a):
	var c=a.city
	return not c.foot and not c.online and not c.shared81 and not c.busy34 and not a.street.shared.live and not a.waves.v.active and a.street.life.idle(a) and not a.street.life.law.level and absf(c.speed)<.28 and absf(sin(c.yaw))<.32

func tick(a,dt,brake):
	var c=a.city
	if not brake: reset=false
	if crossing:
		if not available(a):
			deck.position=DOCK[from]
			c.pos=deck.position+offset
			crossing=false
			return true
		age=minf(duration,age+dt)
		deck.position=DOCK[from].lerp(DOCK[1-from],smoothstep(0.,duration,age))
		c.pos=deck.position+offset
		c.time+=dt
		c.flooded=c.remaining()<24.
		if age>=duration:
			crossing=false
			reset=true
			c.parking=c.pos
			c.parked_yaw=c.yaw
		return true
	var i=near(c)
	if i<0 or reset or not brake or not available(a):
		hold=0.
		return false
	hold+=dt
	if hold<1.2: return false
	hold=0.
	from=i
	offset=c.pos-DOCK[i]
	deck.position=DOCK[i]
	duration=9. if a.street.harbor.modes[2]==3 else 12.
	age=0.
	crossing=true
	c.speed=0.
	c.impact=0.
	return true
