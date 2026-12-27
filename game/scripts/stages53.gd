extends "res://scripts/scenography53.gd"

# Additional sets share the six campaign palettes but have their own props.
const TIDE=6
const DARKROOM=7
static func theme(id:int)->int:
	if id<36: return [1,0,3,5,TIDE,4][id/6]
	if id>=53: return [4,DARKROOM,TIDE][id-53]
	return [0,0,1,2,3,4,2,5,4,2,3,0,0,3,5,1][id-36]

func set_piece(k:int,id:int):
	# A dark rear wall and canted wings frame the controls even with fog off.
	if k!=3:
		put(0,3,-6.47,12,6.1,.19,["25374d","1c3e3d","542536","233649","2e152d","142234","0d213b","42192c"][k])
		for s in [-1,1]:
			for j in 4:
				put(s*(4.15+j*.42),2.44,-4.55+.53*j,.52,5.08,.74,INK if j%2 else IRON)
			for y in [.23,4.87]: put(0,y,-6.21,11,.17,.22,OAK)
	match k:
		0:
			for s in [-1,1]:
				for i in 3:
					var x=s*(1.71+i*.69)
					put(x,2.52,-5.24,.5,5.21,.5,IRON,"pole")
					for j in 4: put(x,3.54+.24*j-.31*i,-5.24,.72,.127,.72,IVORY,"pole")
					put(x,1.22,-5.24,.68,.13,.68,BRASS,"pole")
			put(0,4.89,-4.86,8.5,.31,.52,BRASS)
			for j in 12: put((j-5.5)*.64,4.89,-4.58,.22,.33,.045,INK,"box",.47)
			var dx=.52*sin(id)
			for s in [-1,1]: put(dx+s*.27,3.61,-4.85,.055,2.5,.06,IVORY)
			cogs(dx,2.36,-4.83,.56,12,.3,BRASS)
			put(dx,1.53,-4.9,.14,.83,.14,IRON)
			arch(dx,1.11,-4.9,.33,-.36,.13,.16,BRASS,8)
		1:
			disk(1.38,3.51,-6.11,1.07,.15,"e3ac62")
			for s in [-1,1]:
				A.tree(w,Vector3(3.43*s,0,-5),s,id)
				for j in 7:
					var x=s*(3.92-.492*j)
					var y=2.91+1.6*sin(.24*j)
					put(x,y,-4.76,1.37,.78,.9,"477349" if j%2 else "2c5b46","gem",s*.43)
					put(x,y-.68,-4.7,.044,1.15,.048,OAK)
					put(x,y-1.21+.24*sin(j+id),-4.7,.23,.39,.25,"ea9c41","gem")
			for j in 16:
				var x=(j-7.5)*.49
				put(x,.35,-5.21,.64,1.92+.83*cos(j*2.),.6,"346852" if j%2 else "728043","roof",.45*cos(j))
		2:
			for j in 15:
				var x=(j-7)*.53
				var c="a74042" if j%2 else IVORY
				put(x,3.79,-4.49,.53,.17,2.33,c,"box",0.,.37)
				disk(x,3.34,-3.39,.265,.14,c)
			for s in [-1,1]:
				for j in 9: put(s*3.,.22+j*.37,-3.53,.28,.37,.28,IVORY if j%2 else "b44249","pole")
			cogs(0,1.69,-5.78,1.36,16,.21,BRASS)
			for j in 8:
				var a=j*PI/4+id
				disk(1.17*sin(a),1.69+1.17*cos(a),-5.56,.171,.12,"c04c54" if j%2 else IVORY)
		3:
			for j in 5: A.stacks(w,Vector3((j-2)*2.,0,-5.6),id+j)
			for s in [-1,1]:
				put(s*2.39,2.42,-4.93,.11,4.93,.19,BRASS)
				for h in [1.01,2.83,4.21]: disk(s*2.39,h,-4.79,.15,.12,IVORY)
		4:
			for s in [-1,1]:
				for j in 8:
					var x=s*(1.91+.29*j)
					put(x,2.56,-4.56+.16*cos(j*3),.47,5.27,.44,"94314f" if j%2 else "68223f","pole")
					put(x,1.89,-4.56+.16*cos(j*3),.49,.16,.46,BRASS,"pole")
				for j in 4:
					put(s*(1.56-.19*j),4.3+.16*j,-4.28,.61,2.8,.47,"a93554","gem",-.91*s)
			# Oversized porcelain half-mask. Eye sockets stay dark.
			put(0,2.47,-5.57,2.64,3.12,.82,"d6ac85","gem")
			for s in [-1,1]:
				put(s*.54,2.73,-5.18,.79,.43,.12,DARK,"gem",s*.29)
				put(s*.57,3.09,-5.18,.87,.084,.093,BRASS,"box",s*.29)
			put(0,2.34,-5.12,.31,.76,.36,IVORY,"roof")
			arch(0,1.94,-5.19,.51,-.27,.07,.11,DARK,9)
			for i in 11: disk((i-5)*.52,.41,-4.33,.12,.19,BONE)
		5:
			for s in [-1,1]:
				cogs(s*2.36,2.83,-5.38,1.33,20,id*.35,BRASS)
				cogs(s*1.25,1.02,-5.4,.74,12,.15,IVORY)
				put(.18*s,2.84,-5.04,.086,3.32,.072,BRASS)
			disk(0,1.23,-4.99,.51,.22,BRASS)
			disk(0,1.23,-4.83,.41,.097,IVORY)
			A.dial(w,Vector3(0,3.76,-5.1),1.11,0.)
		TIDE:
			for j in 3:
				var x=(j-1)*2.87
				for d in 3: disk(x,2.27,-5.84+d*.081,1.41-.12*d,.094,[BRASS,INK,"22687d"][d])
				for n in 10: disk(x+1.31*sin(n*TAU/10),2.27+1.31*cos(n*TAU/10),-5.77,.056,.055,IVORY)
				for n in 5:
					var fx=x+.62*sin(n*3.1+j+id)
					var y=1.61+n*.33
					var c="68bfb2" if n%2 else "11374c"
					put(fx,y,-5.56,.47,.19,.09,c,"gem")
					put(fx-.24,y,-5.56,.16,.19,.07,c,"box",PI/4)
				for n in 3: disk(x+.38+n*.09,2.51+n*.164,-5.54,.039+n*.013,.04,"93c5be")
		DARKROOM:
			for n in 2:
				put(0,2.47+1.36*n,-5.12,9.,.035,.04,IVORY)
				for j in 7:
					var x=(j-3)*1.13
					var y=1.97+n*1.36
					var t=.146*sin(j+4*n)
					put(x,y,-5.12,.86,1.03,.04,"ca9d86","box",t)
					put(x,y+.04,-5.08,.76,.82,.05,IRON if j%2 else DARK,"box",t)
					put(x,y+.49,-5.03,.073,.27,.11,BRASS)
					disk(x,y+.16,-5.03,.16,.035,"834059")
					put(x,y-.17,-5.03,.51,.32,.11,"733355","gem")
	for s in [-1,1]:
		for i in 6:
			put(s*(2.33+.47*i),.007,-1.7,.43,.024,8.7,IRON if i%2 else INK)
		put(s*2.06,.02,-1.64,.045,.023,8.6,BRASS)

func console(k:int):
	var col=[IRON,"41684b","97414a",OAK,"772542",INK,"2b5b69","51324c"][k]
	put(0,.76,-1.23,1.85,.124,.65,col)
	put(0,.793,-.903,1.87,.022,.035,BRASS)
	put(0,.606,-1.2,1.71,.19,.39,INK)
	for i in 13:
		put((i-6)*.121,.611,-.983,.093,.132,.065,col if i%2 else OAK)
	for s in [-1,1]:
		put(.72*s,.34,-1.23,.205,.74,.297,col,"pole" if k%2 else "box",s*.14)
		for y in [.062,.493]:
			put((.768-y*.14)*s,y,-1.23,.262,.064,.34,BRASS,"pole" if k%2 else "box")
		put(.42*s,.838,-1.23,.499,.033,.495,BRASS,"pole")
		if k in [0,5,6]: cogs(.61*s,.531,-.906,.17,10,.23,BRASS)
		if k in [2,4]: arch(.33*s,.544,-.946,.32,-.22,.057,.044,IVORY,7)

func grip(ink,lever,k:int):
	var casing=Node3D.new()
	lever.add_child(casing)
	var p=Vector3(0,0,.097)
	match k:
		1:
			ink.shape(casing,Vector3(0,.207,0),Vector3(.028,.12,.033),OAK,"pole")
			ink.shape(casing,Vector3(.081,.221,0),Vector3(.192,.078,.073),"7f9849","gem").rotation.z=.39
		4:
			for s in [-1,1]: ink.shape(casing,p+Vector3(s*.066,.048,0),Vector3(.11,.062,.032),DARK,"gem").rotation.z=s*.37
			ink.shape(casing,p-Vector3.UP*.088,Vector3(.084,.041,.018),DARK,"gem")
		2,5,6:
			for i in 8:
				var t=i*PI/4
				ink.shape(casing,Vector3(.17*sin(t),.189*cos(t),0),Vector3(.064,.062,.124),BRASS).rotation.z=-t
			ink.shape(casing,p,Vector3(.097,.05,.097),IVORY,"pole").rotation.x=PI/2
		_:
			for s in [-1,1]: ink.shape(casing,Vector3(0,.13*s,0),Vector3(.355,.039,.185),BRASS)
			ink.shape(casing,p,Vector3(.147,.044,.032),IVORY)
	ink.combine(casing,"stage53-"+str(k))

# Keep the node origin used by free_at, line of sight and hit tests.
static func relic(ink,parent,p:Vector3,index:int):
	var gem=Node3D.new()
	parent.add_child(gem)
	gem.position=p
	var tone="37eed1" if index<3 else LAMP
	ink.shape(gem,Vector3(0,-.896,0),Vector3(.874,.187,.874),INK,"pole")
	ink.shape(gem,Vector3(0,-.512,0),Vector3(.39,.73,.39),IRON,"pole")
	for y in [-.81,-.19]: ink.shape(gem,Vector3.UP*y,Vector3(.58,.074,.58),BRASS,"pole")
	if index<3:
		ink.shape(gem,Vector3.UP*.312,Vector3(.47,.87,.47),tone,"gem")
		for n in 4:
			var side=Vector3(sin(n*PI/2),0,cos(n*PI/2))
			ink.shape(gem,side*.305+Vector3.UP*.211,Vector3(.067,.81,.067),BRASS,"pole")
		for n in index+1: ink.shape(gem,Vector3.UP*(.674+n*.116),Vector3(.62,.061,.62),tone,"pole")
	else:
		for s in [-1,1]:
			ink.shape(gem,Vector3(.395*s,.38,0),Vector3(.14,1.1,.19),tone)
			ink.shape(gem,Vector3(.266*s,.92,0),Vector3(.19,.51,.19),tone).rotation.z=s*.86
		ink.shape(gem,Vector3.UP*1.07,Vector3(.31,.28,.28),IVORY,"gem")
	ink.combine(gem,"maze53-pin"+str(index))
	return gem

static func watcher(ink,parent):
	var ghost=Node3D.new()
	parent.add_child(ghost)
	ghost.position=Vector3(10,1,10)
	ink.shape(ghost,Vector3(0,-.25,0),Vector3(.91,1.31,.65),"4f1838","roof")
	ink.shape(ghost,Vector3(0,.19,0),Vector3(.97,.64,.65),"742947","gem")
	ink.shape(ghost,Vector3(0,.598,0),Vector3(.61,.673,.51),IVORY,"gem")
	for s in [-1,1]:
		ink.shape(ghost,Vector3(s*.121,.64,.241),Vector3(.216,.135,.117),DARK,"gem").rotation.z=s*.33
		ink.shape(ghost,Vector3(s*.421,.013,0),Vector3(.141,.886,.19),INK,"pole").rotation.z=s*.27
		ink.shape(ghost,Vector3(s*.206,.807,0),Vector3(.087,.38,.091),BRASS,"roof").rotation.z=-s*.48
		for j in 3:
			ink.shape(ghost,Vector3(s*.507,-.521,.084*j),Vector3(.052,.37,.056),IVORY,"roof").rotation.z=PI+s*.13
	for j in 5: ink.shape(ghost,Vector3((j-2)*.054,.441,.19),Vector3(.027,.145,.082),DARK)
	ink.combine(ghost,"maze53-watcher")
	for s in [-1,1]: ink.shape(ghost,Vector3(s*.135,.646,.299),Vector3(.093,.054,.03),"ff6162","gem")
	return ghost
