extends RefCounted

const DARK:="182537"
const IRON:="33465b"
const BRASS:="b57348"
const BONE:="ffe1ae"
const Lamp=preload("res://scripts/lanterns.gd")
const Beam=preload("res://scripts/scenery.gd")
static var painted:={}
static func material(style:int):
	var key:=style
	if not painted.has(key):
		var mat:=ShaderMaterial.new()
		if style<0: mat.shader=preload("res://scripts/enamel31.gdshader")
		else:
			mat.shader=preload("res://scripts/patina.gdshader")
			mat.set_shader_parameter("patina",preload("res://assets/patina.png"))
			mat.set_shader_parameter("surface",style)
		painted[key]=mat
	return painted[key]

static func layer(color:String,region:int)->int:
	if color in ["37eed1","72bdff","ff6162","fff6ac","fb90c4","ffbf57","ce9bff","ffe1ae","12243a"]: return -1
	if color in [DARK,IRON,BRASS,"0b1020","c57947","374054","293849","293058","1b2334","384651"]: return 2
	if color in ["582337","3c3444","46556b","51262f","472d42"]: return 3
	if color in ["603f34","492d2d","905038","873845","60263c","524239","3e162d","253346"] or region in [1,4]: return 1
	return 0

static func station(w):
	# A radial iron roof, copper rings, lamps and an inlaid platform edge.
	for j in 28:
		var a:=TAU*j/28
		var b:=TAU*(j+1)/28
		var d:=Vector3(sin(a),0,cos(a))
		var e:=Vector3(sin(b),0,cos(b))
		for ring in [1.73,3.85,5.63]:
			var h:float=6.7-ring*.48
			Beam.beam(w,d*ring+Vector3.UP*h,e*ring+Vector3.UP*h,.106,BRASS if ring<2. else DARK)
		Beam.beam(w,d*1.74+Vector3.UP*5.87,d*5.65+Vector3.UP*4.,.082,IRON)
		if j%2==0:
			Beam.beam(w,d*4.85+Vector3.UP*4.34,d*4.85+Vector3.UP*3.25,.04,BRASS)
			w.block(d*4.85+Vector3.UP*3.16,Vector3(.34,.21,.34),BRASS,"roof")
			w.block(d*4.85+Vector3.UP*3.03,Vector3.ONE*.2,"fff6ac","gem")
			w.block(d*5.63+Vector3.UP*1.97,Vector3(.19,4.,.19),IRON,"pole")
		else:
			var p:=d*3.38+Vector3.UP*.024
			Beam.beam(w,p,e*3.38+Vector3.UP*.024,.035,"c57947")
	for i in 12:
		var a:=i*TAU/12
		w.block(Vector3(1.28*sin(a),.024,1.28*cos(a)),Vector3(.065,.012,.22),"ffbf57","box",Vector3(0,a,0))

static func trail(w,walk):
	var id:int=walk.stage_id
	var region:int=walk.sector
	var color:String=Lamp.COLOURS[region]
	var wood:="603f34"
	var path=walk.points
	var rng:=RandomNumberGenerator.new()
	rng.seed=4517*id+99
	var stations:=[]
	for i in range(1,path.size()):
		# Three set pieces. Keep the two echo sockets and lateral bridge clear.
		if walk.basin and (i<=2 or (i>walk.basin.first and i<=walk.basin.last)): continue
		if i not in [1,2,3,path.size()/2,path.size()-2] and (i+id)%4: continue
		var d:Vector3=(path[i]-path[i-1]).normalized()
		var s:=d.cross(Vector3.UP)
		var m:Vector3=path[i]-2.*d
		var yaw:=atan2(-d.x,-d.z)
		var rot:=Vector3(0,yaw,0)
		var reach:=2.46 if region!=1 else 2.94
		var height:float=3.88+float((i+id)%4)*.36
		for side in [-1,1]:
			var n:Vector3=s*side
			var foot:Vector3=m+n*reach
			if walk.basin and walk.basin.inside(foot): continue
			if walk.near_path(foot,1.95) or (absf(foot.z+4.)<1.6 and absf(foot.x)<4.6): continue
			if stations.any(func(p): return p.distance_to(foot)<2.95): continue
			stations.append(foot)
			match region:
				0:
					# Relay gallery. Caged inspection windows and overhead steam pipes.
					w.block(foot+Vector3.UP*1.6,Vector3(.2,5.42,3.94),"46556b","box",rot)
					for y in [.34,2.52,3.3]:
						Beam.beam(w,foot-n*.22+Vector3.UP*y-d*1.94,foot-n*.22+Vector3.UP*y+d*1.94,.114,BRASS)
					for k in 3:
						var p:Vector3=foot+d*(k-1)*1.25-n*.13+Vector3.UP*1.63
						w.block(p,Vector3(.08,1.39,1.12),DARK,"box",rot)
						w.block(p-n*.052,Vector3(.04,1.21,.97),"355f77" if k else "6891a0","box",rot)
						for j in 4:
							w.block(p-n*.09+d*(j-1.5)*.24,Vector3(.04,1.25,.036),IRON,"box",rot)
						w.block(p-n*.08,Vector3(.06,.069,1.),IRON,"box",rot)
					for k in 3:
						var p:Vector3=m+n*(1.17+.28*k)+Vector3.UP*3.49
						Beam.beam(w,p-d*2.,p+d*2.,.184,BRASS if k==1 else IRON)
						w.block(p,Vector3(.26,.26,.12),DARK,"box",rot)
				1:
					# Crooked orchard with exposed root fans and hanging lantern fruit.
					var fork:Vector3=foot+n*.45+Vector3.UP*3.4
					Beam.beam(w,foot-Vector3.UP*2.,fork,.65,wood)
					for k in 5:
						var drift:float=rng.randf_range(-1.73,1.73)
						var branch:Vector3=fork+d*drift+n*rng.randf_range(-1.7,1.5)+Vector3.UP*rng.randf_range(.41,2.14)
						Beam.beam(w,fork-Vector3.UP*.55,branch,.19,wood)
						w.block(branch,Vector3(2.17,2.85,2.28),["143a38","265042","142531"][k%3],"roof")
						if k%2==0: w.block(branch+Vector3.UP*.86,Vector3(1.63,2.76,1.66),"143734","roof")
						Beam.beam(w,foot+Vector3.UP*.51,foot+d*drift-n*.83-Vector3.UP*.7,.21,wood)
						if k%2==0:
							var tip:=branch-Vector3.UP*1.36
							Beam.beam(w,branch,tip,.023,BRASS)
							w.block(tip,Vector3(.18,.31,.18),"ff6162" if k else BONE,"gem")
				2:
					# Fairground stalls, torn awnings, teeth and prize masks.
					w.block(foot+Vector3.UP*.19,Vector3(.85,1.55,3.62),"582337","box",rot)
					w.block(foot+Vector3.UP*1.,Vector3(1.14,.11,3.82),wood,"box",rot)
					for k in 9:
						var p:Vector3=foot+d*(k-4)*.396+Vector3.UP*2.83
						Beam.beam(w,p+n*.54,p-n*.86-Vector3.UP*.29,.397,"873845" if k%2 else "e5b582")
						w.block(p-n*.83-Vector3.UP*.55,Vector3(.36,.43,.36),"873845" if k%2 else "e5b582","roof",Vector3(PI,0,0))
						if k%2==1:
							var doll:Vector3=foot+d*(k-4)*.395+Vector3.UP*1.32
							w.block(doll,Vector3(.45,.48,.46),"bf956b","gem")
							for eye in [-1,1]: w.block(doll-n*.199+d*.081*eye,Vector3.ONE*.077,DARK,"gem")
					for end in [-1,1]: w.block(foot+d*1.71*end+Vector3.UP*1.95,Vector3(.09,1.94,.09),BRASS,"pole")
				3:
					# Archive drawers with brass pulls, shelves and missing volumes.
					w.block(foot+Vector3.UP*2.2,Vector3(.41,5.3,3.91),"3c3444","box",rot)
					for shelf in 6:
						var v:Vector3=foot-n*.28+Vector3.UP*(.26+shelf*.62)
						w.block(v,Vector3(.54,.075,3.79),wood,"box",rot)
						for j in 5:
							if (j*7+shelf+id)%8==0: continue
							var p:Vector3=v+d*(j-2)*.736+Vector3.UP*.306
							w.block(p,Vector3(.55,.498,.69),["33465b","46556b","37496a"][(j+shelf)%3],"box",rot)
							w.block(p-n*.296,Vector3(.094,.089,.215),BRASS if (j+shelf+id)%9 else color,"box",rot)
				4:
					# Alternate a proscenium, suspended portraits and empty rigging.
					var variant:=(id+i+int(side>0))%3
					var open_stage:=id%5==4 and i%2==1
					if not open_stage:
						w.block(foot+Vector3.UP*1.5,Vector3(.32,5.,3.92),"210f22","box",rot)
						for k in 6:
							var p:Vector3=foot-n*.29+d*(k-2.5)*.62
							w.block(p+Vector3.UP*2.35,Vector3(.42,4.2,.72),"681a32" if k%2 else "340f25","pole")
					for y in [.35,1.04,3.98]:
						var p:Vector3=foot-n*.73+Vector3.UP*y
						Beam.beam(w,p-d*1.91,p+d*1.91,.094,BRASS)
					for j in 3:
						var p:Vector3=foot+d*(j-1)*1.24-n*.82+Vector3.UP*(1.71+.11*cos(id+j))
						if open_stage or variant==1:
							Beam.beam(w,p+Vector3.DOWN*.64,p+Vector3.UP*2.43,.026,BRASS)
							w.block(p,Vector3(.34,1.18,.34),"121324","roof")
							w.block(p+Vector3.UP*.54,Vector3(.19,.28,.19),"fff6ac","gem")
						elif variant==0 or j==1:
							# Spectators in mourning. Inset eyes and stitched mouths.
							w.block(p+Vector3.DOWN*.48,Vector3(.46,.79,.78),"161327","roof")
							w.block(p,Vector3(.38,.57,.44),"c5ad8d","gem")
							for eye in [-1,1]:
								var socket:Vector3=p-n*.166+d*.081*eye
								w.block(socket,Vector3(.055,.122,.104),"100c1e","box",rot)
								w.block(socket-n*.028,Vector3.ONE*.038,"ff6162")
							w.block(p-n*.175-Vector3.UP*.138,Vector3(.041,.045,.147),DARK,"box",rot)
				5:
					# Pendulum shafts with suspended weights.
					for k in 3:
						var p:Vector3=foot+d*(k-1)*1.2
						var tip:Vector3=p+Vector3.UP*(.38+fposmod(id+k*.83,2.4))
						Beam.beam(w,p-Vector3.UP*3.,p+Vector3.UP*5.2,.055,BRASS)
						w.block(tip,Vector3(.44,1.48,.44),IRON if k%2 else BRASS,"pole")
						for y in [-.58,.58]: w.block(tip+Vector3.UP*y,Vector3(.46,.13,.46),color if k==0 else "905038","pole")
		if i==1 or (i+id)%3==0:
			portal(w,m,s,d,region,id+i)
		if region in [0,3,4,5]:
			var top:=m+Vector3.UP*height
			Beam.beam(w,top-s*2.66,top+s*2.66,.25,DARK)
			for k in [-1,1]:
				Beam.beam(w,top+s*k*2.2,top+s*k*1.12-Vector3.UP*.86,.116,BRASS)
			if region==0 or region==3:
				w.block(top-Vector3.UP*.22,Vector3(1.95,.09,.16),BONE,"box",rot)
		if region==2:
			for j in 13:
				var p:Vector3=m+s*(j-6)*.38+Vector3.UP*(3.6+.068*(j-6)*(j-6))
				if j<12: Beam.beam(w,p,p+s*.38+Vector3.UP*(.068*(2*j-11)),.04,DARK)
				w.block(p-Vector3.UP*.141,Vector3.ONE*.156,[BONE,color,"37eed1"][j%3],"gem")

# Raised architectural silhouettes. Never place a solid in hand or head space.
static func portal(w,m:Vector3,s:Vector3,d:Vector3,r:int,seed_id:int):
	var tone:String=Lamp.COLOURS[r]
	var peak:=m+Vector3.UP*(3.46+.15*(seed_id%3))
	for side in [-1,1]:
		var edge:Vector3=peak+s*side*1.92
		var knee:=edge-Vector3.UP*.84
		match r:
			0:
				for k in 3:
					var v:=knee+d*(k-1)*.19
					Beam.beam(w,v,v-s*side*.73+Vector3.UP*.64,.075,BRASS if k==1 else IRON)
				Beam.beam(w,knee,knee+Vector3.UP*1.35,.15,DARK)
			1:
				var fork:Vector3=knee+s*side*.37
				Beam.beam(w,fork-Vector3.UP*2.36,fork,.27,"442934")
				Beam.beam(w,fork,peak+d*.52,.21,"593139")
				for k in 4:
					var thorn:Vector3=fork.lerp(peak+d*.52,.18*k)
					Beam.beam(w,thorn,thorn+Vector3.UP*(.45+.26*k)+s*side*.16,.079,"351f2b")
					var bud:Vector3=thorn-Vector3.UP*(.24+.17*(k%2))
					Beam.beam(w,bud,thorn,.024,DARK)
					w.block(bud,Vector3(.13,.21,.13),"ffbf57" if k==1 else "ff6162","gem")
			2,4:
				var top:=peak+Vector3.UP*.31
				for j in 7:
					var a:=j*PI/14.
					var b:=(j+1)*PI/14.
					var p:Vector3=top+s*side*sin(a)*1.94+Vector3.UP*(cos(a)-1.)*.95
					var q:Vector3=top+s*side*sin(b)*1.94+Vector3.UP*(cos(b)-1.)*.95
					Beam.beam(w,p,q,.18,"7a2340" if r==4 else "532535")
					w.block((p+q)*.5-d*.105,Vector3.ONE*.091,"ffe1ae" if j%2 else tone,"gem")
				if r==4:
					Beam.beam(w,knee,edge+Vector3.UP*1.21,.17,BRASS)
					Beam.beam(w,knee,knee-Vector3.UP*1.51,.06,"411827")
			3:
				Beam.beam(w,knee,peak,.21,IRON)
				Beam.beam(w,knee+Vector3.UP*.22,peak+Vector3.UP*.22,.05,BRASS)
				for k in 4:
					var card:=knee.lerp(peak,.15+k*.23)
					Beam.beam(w,card,card-Vector3.UP*.29,.029,DARK)
					w.block(card-Vector3.UP*.34,Vector3(.19,.21,.06),tone if k==1 else BONE,"box",Vector3(.15,k*.8,.31))
			5:
				Beam.beam(w,knee,peak,.17,BRASS)
				var axis:=knee+Vector3.UP*.39
				for k in 12:
					var a:=TAU*k/12
					var v:=Vector3.UP*cos(a)+s*sin(a)
					Beam.beam(w,axis+v*.39,axis+v*.63,.112,tone if k%3==0 else BRASS)
					if k%3==0: Beam.beam(w,axis,axis+v*.4,.057,DARK)
