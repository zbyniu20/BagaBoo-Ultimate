extends "res://scripts/scenography53.gd"
const P=preload("res://scripts/props64.gd")
const SITES=["Compass","Rosette","Chronos","Parcel","Diver","Reel","Valve","Bell","Masque","Coil"]
const ISLANDS=["Compass","Leaves","Lantern","Valve","Bell","Chronos","Coil","Diver"]

func ward(site:int,hue:String):
	# Within each unwalkable fixture corner. The graph, exits and puzzles stay open.
	match site:
		0:
			for j in 6:
				put((j-2.5)*.24,2.38,.081,.187,.48,.035,IRON if j%2 else INK)
				put((j-2.5)*.24,2.45,.107,.115,.045,.02,IVORY)
			for s in [-1,1]: put(s*.68,.5,0,.135,1.,.139,IRON)
		1:
			for j in 3:
				put(0,.27+j*.29,.52-j*.41,1.56,.09,.38,"632f40")
				for s in [-1,1]: put(s*.52,.39+j*.29,.38-j*.41,.37,.31,.093,"9d4758","gem")
		2:
			put(0,.931,-.45,.815,.18,.55,IVORY,"gem")
			put(0,.889,.343,1.15,.095,.949,"398692")
			put(0,.945,.321,1.17,.029,.081,"74b7af")
			for s in [-1,1]:
				put(s*.57,.63,.1,.047,.55,1.35,IRON)
				put(s*.566,.735,.06,.076,.064,1.48,IVORY)
				for z in [-.49,.62]:disk(s*.47,.15,z,.116,.107,IRON)
			put(.714,1.36,-.44,.05,2.54,.061,IVORY)
			put(.61,2.64,-.44,.27,.055,.047,IRON)
			put(.494,2.35,-.44,.216,.33,.13,"729b9f")
		3:
			for s in [-1,1]:put(.76*s,1.25,0,.062,2.43,.68,IRON)
			for j in 7:put(.214*(j-3),2.52,0,.214,.248,.917,"8e3156" if j%2 else IVORY)
		4:
			for y in [.18,.45,2.51,2.76]: put(0,y,0,1.683,.103,1.683,BRASS,"pole")
			for s in [-1,1]:
				put(.62*s,1.46,.461,.065,2.15,.063,IRON)
				for j in 4: put(.411*s+.055*sin(2*j),.811+j*.336,.749,.066,.094,.069,"86b4bd","gem")
		5:
			for i in 3:
				for j in 4:put(.52*i-.52,.289+.54*j,.39,.148,.038,.045,BRASS)
			put(0,2.44,0,1.69,.13,.94,OAK)
		6:
			for y in [.186,.83,1.59,2.31]: put(0,y,0,1.74-y*.32,.085,1.74-y*.32,IRON,"pole")
			for i in 5: put(.142*(i-2),.54,.824,.064,.62,.06,INK)
			put(0,2.69,0,.891,.61,.89,OAK,"pole")
		7:
			for j in 5:
				var tall=3.-absf(j-2)*.74
				put((j-2)*.31,tall-.15,0,.31,.11,.31,BRASS,"pole")
				put((j-2)*.31,tall-.357,.134,.125,.186,.035,INK)
			put(0,.5,0,1.64,.42,.55,OAK)
		8:
			for s in [-1,1]:
				put(.44*s,1.62,0,.67,.155,.62,IVORY,"pole")
				for i in 3:disk(.44*s,.94+.19*i,.301,.043,.039,BRASS)
				put(.44*s,2.17,0,.66,.095,.58,IRON,"pole")
		9:
			for i in 3:
				for j in 5:
					put(.18*(j-2),.52+i*.87,.503,.072,.15+absf(.31*sin(i+j)),.037,"648284")
			for s in [-1,1]: put(.65*s,2.65,0,.062,.77,.07,BRASS,"pole",-.47*s)
	for s in [-1,1]:
		put(.902*s,.066,.37,.055,.052,1.17,IRON)
		put(.86*s,.079,.886,.103,.057,.08,hue)

static func clinic(d):
	var marks=[]
	for cell in d.graph:
		var p=d.center(cell)
		if cell==d.start_cell or (cell.x*7+cell.y*11+d.site)%6==0:
			marks.append(P.place(p+Vector3(-1.51,2.86,-.536),.483))
	P.repeat(d.shell,SITES[d.site],marks,13.)

static func lobby(w):
	var lanterns=[]
	for s in [-1,1]:
		for z in [-4.6,-1.7,1.2,4.1]:
			var q=Vector3(s*3.58,3.54,z)
			lanterns.append(P.place(q,.91))
			A.rod(w,q+Vector3.UP*.38,q+Vector3.UP*2.39,.037,BRASS)
			A.rod(w,q+Vector3.UP*1.14,q+Vector3(s*2.27,.79,0),.087,IRON)
	P.repeat(w,"Lantern",lanterns)
	if signboard==null:
		var join=SurfaceTool.new()
		join.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 7:
			var theta=(i-3)*.51
			var key=["Horn","Coil","Masque","Compass","Valve","Reel","Codex"][i]
			var pivot=Vector3(0,2.675 if i!=3 else 2.45,-4.13).rotated(Vector3.UP,theta)
			join.append_from(P.meshes[key],0,P.place(pivot,.389 if i!=3 else .25,theta))
		signboard=join.commit()
	var signs=MeshInstance3D.new()
	signs.mesh=signboard
	signs.material_override=P.finish
	signs.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(signs)
	# Brass numeral strokes share the station's existing opaque batch.
	for i in 4:
		var center=Vector3(.982*sin(i*PI*.5),3.7+.982*cos(i*PI*.5),-5.31)
		var roman=["XII","III","VI","IX"][i]
		for j in roman.length():
			var base=center+Vector3.RIGHT*(j-(roman.length()-1)*.5)*.117
			var symbol=roman[j]
			if symbol=="I":
				w.block(base,Vector3(.027,.18,.041),IVORY)
			else:
				for s in [-1,1]:
					var v=symbol=="V"
					w.block(base+Vector3.RIGHT*(.034*s if v else 0.),Vector3(.025,.19,.04),IVORY,"box",Vector3(0,0,-s*.36 if v else s*.51))

static var signboard:ArrayMesh

static func island(w,k:int,spots:Array):
	var poses=[]
	for j in 5:
		var p:Vector3=spots[j]
		for s in [-1,1]:
			var foot=p+Vector3(2.37*s,0,1.08)
			poses.append(P.place(foot+Vector3.UP*1.69,.66,-s*.5))
			w.block(foot+Vector3.UP*.73,Vector3(.148,1.46,.149),OAK,"pole")
			w.block(foot+Vector3.UP*1.38,Vector3(.45,.12,.45),BRASS,"pole")
	P.repeat(w,ISLANDS[k],poses,29.)

static func stage(w,k:int,id:int):
	var emblem=P.TOKENS[k]
	var shapes=[]
	for s in [-1,1]:
		var h=2.03+.23*sin(id*2.91)
		shapes.append(P.place(Vector3(s*1.93,h,-2.323),.61,-s*.46,s*.083))
		A.rod(w,Vector3(s*1.93,h+.23,-2.33),Vector3(s*1.93,3.12,-2.33),.023,BRASS)
	P.repeat(w,emblem,shapes)
	var c=["204958","48613c","842832","602d37","652045","193245","18435e","632537"][k]
	for s in [-1,1]:
		for j in 5:
			var at=Vector3(s*(1.15+j*.19),.018,-2.91)
			w.block(at,Vector3(.178,.019,5.13),c if j%2 else INK)
		w.block(Vector3(s*.977,.019,-2.91),Vector3(.048,.017,5.12),BRASS)
	if id in [6,12,18,24,30,36,42,48,54]:
		P.show_piece(w,"Chronos",Vector3(0,3.13,-3.55),.814)

# Above the play area and outside all reach volumes. One draw per venue.
static func crest(w,key:String,x:float,z:float,height:float,hue:String):
	var pair=[]
	for s in [-1,1]:
		var pin=Vector3(x*s,height,z)
		pair.append(P.place(pin,1.08,-s*.273))
		w.block(pin+Vector3.BACK*-.41,Vector3(1.37,1.37,.13),INK,"box",Vector3(0,0,.7854))
		for y in [-.94,.94]:
			w.block(pin+Vector3(0,y,-.4),Vector3(.32,.33,.2),hue,"gem")
		for i in 3:
			w.block(pin+Vector3((1.12+.31*i)*s,.42,-.45),Vector3(.24,1.47-.28*i,.124),hue if i==0 else BRASS)
	P.repeat(w,key,pair,33.)
