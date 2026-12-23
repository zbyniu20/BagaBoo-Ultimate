extends RefCounted

const COLORS := ["37eed1","ba82ff","ff6162","ffaa36","7dada2","4375a4","fb90c4","3dca64","6f51af","ffeabc","6e8fa7","151927","c5db4e","ef744f","88caff","d48c60","a4e7e0","cb3b68","fff6ac","f8c340"]
const MODELS := [["Czapka","Cap"],["Słuchawki","Headphones"],["Nurek","Diver"],["Sygnał","Signal"],["Sowa","Owl"],["Magik","Magician"],["Strażak","Firefighter"],["Rogi","Horns"],["Wirnik","Propeller"],["Korona","Crown"]]
static func required(id:int)->int:
	return 10*((id-1)/20)+2*((id-1)%20)
static func make(ink, parent, id:int) -> Node3D:
	var root:=Node3D.new()
	parent.add_child(root)
	if id<1 or id>200: return root
	var col:String=COLORS[(id-1)%20]
	var kind:=(id-1)/20
	var y:=Vector3.UP*.23
	ink.shape(root,y,Vector3(.51,.095,.46),col,"pole")
	match kind:
		0:
			ink.shape(root,y+Vector3.UP*.07,Vector3(.49,.19,.44),col,"gem")
			ink.shape(root,y+Vector3.FORWARD*.19,Vector3(.43,.025,.32),col,"gem")
		1:
			for s in [-1,1]:
				ink.shape(root,Vector3(s*.23,.076,0),Vector3(.052,.37,.09),col)
				ink.shape(root,Vector3(s*.26,0,0),Vector3(.1,.24,.21),col,"gem")
		2:
			ink.shape(root,y,Vector3(.5,.3,.44),col,"gem")
			ink.shape(root,Vector3(0,.27,-.23),Vector3.ONE*.15,"fff6ac","gem")
		3:
			for s in [-1,1]:
				ink.shape(root,Vector3(s*.12,.38,0),Vector3(.018,.31,.018),col,"pole").rotation.z=-s*.35
				ink.shape(root,Vector3(s*.177,.52,0),Vector3.ONE*.078,col,"gem")
		4,7:
			for s in [-1,1]:
				ink.shape(root,Vector3(s*.17,.32,0),Vector3(.17,.28,.13),col,"roof").rotation.z=-s*(.45 if kind==4 else .95)
				if kind==7: ink.shape(root,Vector3(s*.277,.448,0),Vector3(.09,.24,.10),col,"roof")
		5,6:
			ink.shape(root,y,Vector3(.64,.058,.62),col,"pole")
			ink.shape(root,y+Vector3.UP*.12,Vector3(.41,.34,.41),col,"roof" if kind==5 else "gem")
			ink.shape(root,y+Vector3.UP*.065,Vector3(.38,.045,.38),"141627","pole")
		8:
			ink.shape(root,Vector3.UP*.33,Vector3(.045,.15,.045),col,"pole")
			ink.shape(root,Vector3.UP*.407,Vector3(.63,.04,.095),col,"gem")
		9:
			for i in 6:
				ink.shape(root,Vector3(.201*sin(i*PI/3),.35,.17*cos(i*PI/3)),Vector3(.15,.23,.15),col,"roof")
	return root
