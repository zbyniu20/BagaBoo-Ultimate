extends RefCounted

# A physical memento floats above the left cuff. No change to collisions.
const COLLECTION := [
	["Puste miejsce","Empty",0],
	["Dzwoneczek","Bell",1],
	["Ząb Słuchacza","Listener tooth",3],
	["Pęknięta antena","Aerial",6],
	["Oko Ogrodnika","Gardener eye",10],
	["Klucz do reżyserki","Studio key",15],
	["Kostka Archiwum","Archive cube",21],
	["Diabelski młyn","Ferris wheel",30],
	["Klepsydra","Hourglass",45],
	["Korona mgły","Mist crown",60]]
const BRASS := "ffb844"
const DARK := "293058"
const AQUA := "37eed1"
const RED := "ff6162"

static func make(ink, parent: Node3D, id: int) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	if id==0: return root
	match id:
		1:
			ink.shape(root,Vector3.ZERO,Vector3(.85,.84,.85),BRASS,"roof")
			ink.shape(root,Vector3.DOWN*.46,Vector3.ONE*.32,RED,"gem")
		2:
			ink.shape(root,Vector3.ZERO,Vector3(.55,1.05,.48),"fff6ac","roof").rotation.z=2.8
			ink.shape(root,Vector3.UP*.43,Vector3(.62,.27,.54),RED,"gem")
		3:
			for i in [-1,1]:
				ink.shape(root,Vector3(.16*i,.1,0),Vector3(.08,.85,.08),BRASS).rotation.z=-i*.4
				ink.shape(root,Vector3(.34*i,.52,0),Vector3.ONE*.17,RED,"gem")
			ink.shape(root,Vector3.DOWN*.31,Vector3(.75,.28,.43),DARK)
		4:
			ink.shape(root,Vector3.ZERO,Vector3.ONE*.93,"fff6ac","gem")
			ink.shape(root,Vector3.BACK*.35,Vector3.ONE*.53,AQUA,"gem")
			ink.shape(root,Vector3.BACK*.57,Vector3(.14,.28,.12),DARK,"gem")
		5:
			ink.shape(root,Vector3.ZERO,Vector3(.14,1.1,.14),BRASS)
			ink.shape(root,Vector3.UP*.39,Vector3(.53,.48,.18),BRASS,"gem")
			for i in 2: ink.shape(root,Vector3(.15,-.5+i*.22,0),Vector3(.32,.11,.14),BRASS)
		6:
			ink.shape(root,Vector3.ZERO,Vector3.ONE*.65,DARK).rotation=Vector3(.4,.6,.35)
			for i in 3: ink.shape(root,Vector3(0,.18*(i-1),.43),Vector3(.42,.055,.14),AQUA)
		7:
			for i in 8:
				var a := i*PI/4
				ink.shape(root,Vector3(.45*sin(a),.45*cos(a),0),Vector3.ONE*.22,RED if i%2 else BRASS,"gem")
				if i<4: ink.shape(root,Vector3.ZERO,Vector3(.05,.9,.05),AQUA).rotation.z=a
		8:
			for side in [-1,1]:
				ink.shape(root,Vector3.UP*.25*side,Vector3(.59,.5,.59),BRASS,"roof").rotation.z=PI if side==1 else 0.
				ink.shape(root,Vector3.UP*.52*side,Vector3(.78,.08,.78),AQUA,"pole")
		9:
			for i in 6:
				var a := i*PI/3
				ink.shape(root,Vector3(.37*sin(a),0,.37*cos(a)),Vector3(.34,.88,.34),BRASS,"roof")
			ink.shape(root,Vector3.DOWN*.39,Vector3(.98,.17,.98),AQUA,"pole")
	return root
