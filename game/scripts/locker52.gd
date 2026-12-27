extends RefCounted
# Local additions. Never put a new cosmetic ID in the legacy peer bitfield.
const SLOTS=["Głowa|Head","Twarz|Face","Pierś|Chest","Plecy|Back","Dłonie|Hands","Stacja|Station"]
const TOTAL=[68,32,33,42,29,45]
const HUES=["f8b444","77eee5","c382f1","ff686d","d7e9ef","7fc56f","788cf2","db7b52"]
const METAL=["513144","203857","553462","662441","384b62","255648","303260","50342c"]
const MARK=["Bursztyn|Amber","Laguna|Lagoon","Ametyst|Amethyst","Koral|Coral","Srebro|Silver","Mech|Moss","Indygo|Indigo","Miedź|Copper"]
const NAMES=[
["Diadem|Diadem","Nocny peryskop|Night scope","Orion|Orion","Nadajnik|Antenna","Grzebień|Crest","Księżyce|Moons","Ster|Helm","Trójząb|Trident","Wschód|Dawn"],
["Lotnik|Aviator","Ćma|Moth","Okulary nurka|Diving visor","Optyk|Optic"],
["Kompas|Compass","Róża|Rose","Odznaka|Badge","Słońce|Sun","Wir|Vortex"],
["Płetwy|Fins","Iskry|Sparks","Skrzydła|Wings","Para|Steam","Pióra|Feathers","Łuki|Arches"],
["Puls|Pulse","Płomień|Blaze","Fala|Wave","Prąd|Surge"],
["Dzwonnica|Belfry","Bojka|Buoy","Drzewo|Tree","Luneta|Scope","Ogrody|Gardens","Kryształy|Crystals"]]
var slot:=0
var preview:Node3D
var display:Node3D
var cuffs:=[]
var showing:=-2
func worn(j,k:int)->int:
	var n=j.data.get("look52_"+str(k),-1)
	return int(n) if typeof(n) in [TYPE_INT,TYPE_FLOAT] and n>=0 and n<TOTAL[k] else -1
func cost(k:int,i:int)->int:
	return 0 if i<8 else 1+int(23.*(i-8)/(TOTAL[k]-9))
func rows(a):
	var list=[a.line("Zdejmij","Remove")]
	for i in TOTAL[slot]:
		var status="✓  " if i==worn(a.journal,slot) else ("◇  " if cost(slot,i)>a.journal.total52("secret52_") else "")
		list.append(status+NAMES[slot][i/8].get_slice("|",int(a.english))+"  •  "+MARK[i%8].get_slice("|",int(a.english)))
	return list
func make(ink,parent,k:int,i:int):
	var holder=Node3D.new()
	parent.add_child(holder)
	var key="locker52-%d-%d"%[k,i]
	var j=i/8
	var hue=HUES[i%8]
	var dark=METAL[i%8]
	if not ink.rigid_cache.has(key):
		match k:
			0:
				ink.shape(holder,Vector3.ZERO,Vector3(.51,.058,.49),dark,"pole")
				for n in 5+j:
					var r=n*TAU/(5+j)
					var y=.07+(.07 if n%2==0 else .015)+j*.006
					var p=Vector3(sin(r)*.21,y*.5,-cos(r)*.21)
					ink.shape(holder,p,Vector3(.051,y,.051),hue,["roof","pole","box"][j%3]).rotation.z=-sin(r)*j*.056
					if j%2: ink.shape(holder,p+Vector3.UP*y*.5,Vector3.ONE*.056,hue,"gem")
			1:
				ink.shape(holder,Vector3.ZERO,Vector3(.09,.021,.027),hue)
				for s in [-1,1]:
					var p=Vector3(s*.105,0,0)
					var d=Vector3(.178,.115+j*.009,.032)
					ink.shape(holder,p,d,hue,"gem" if j%2==0 else "box").rotation.z=s*j*.12
					ink.shape(holder,p+Vector3.FORWARD*.012,d*.8,dark,"gem" if j%2==0 else "box").rotation.z=s*j*.12
					ink.shape(holder,p+Vector3(-.021,.02,-.029),Vector3(.052,.01,.004),"f3fdfa").rotation.z=.62
			2:
				ink.shape(holder,Vector3.ZERO,Vector3(.22,.047,.22),dark,"pole").rotation.x=PI/2
				for n in 4+j:
					var r=n*TAU/(4+j)
					ink.shape(holder,Vector3(sin(r)*.062,cos(r)*.062,-.026),Vector3(.023,.078,.026),hue,"roof" if j%2 else "gem").rotation.z=-r+j*.27
			3:
				for s in [-1,1]:
					for n in 3+j:
						var p=Vector3((.15+n*.042)*s,.05+n*.028,0)
						ink.shape(holder,p,Vector3(.068,.51-n*.025,.083),hue if n%2 else dark,["gem","roof","pole"][j%3]).rotation.z=-s*(.47+n*.071)
			4:
				for n in 2+j:
					ink.shape(holder,Vector3(.019*(n-(1+j)*.5),0,0),Vector3(.012,.012,.054-.007*absf(n-1.)),hue if n%2 else dark).rotation.y=(j-1)*.34
			5:
				ink.shape(holder,Vector3.ZERO,Vector3(.67,.14,.67),dark,"pole")
				for n in 3+j:
					var r=TAU*n/(3+j)
					var p=Vector3(sin(r)*.19,0,cos(r)*.19)
					var h=.35+.095*(n%3)+j*.045
					ink.shape(holder,p+Vector3.UP*h*.5,Vector3(.11,h,.11),dark,["pole","box","roof"][j%3])
					ink.shape(holder,p+Vector3.UP*h,Vector3(.16,.23,.16),hue,["roof","gem","box"][j%3])
	ink.combine(holder,key)
	holder.get_child(0).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return holder

func refresh(a):
	if is_instance_valid(display): display.free()
	for cuff in cuffs:
		if is_instance_valid(cuff): cuff.free()
	cuffs.clear()
	if a.zone!=-1: return
	var n=worn(a.journal,5)
	if n>=0:
		display=make(a.island,a.world,5,n)
		display.position=Vector3(1.69,.13,-2.62)
	n=worn(a.journal,4)
	if n>=0:
		for hand in a.hands:
			var cuff=make(a.island,hand,4,n)
			cuff.position=Vector3(0,.061,.022)
			cuffs.append(cuff)
func mirror(a):
	var actor=a.gallery.avatar
	for k in 5:
		var n=worn(a.journal,k)
		if n<0: continue
		var parents=[actor.head,actor.head,actor.chest,actor.chest,actor.palms[0]]
		for parent in ([actor.palms[0],actor.palms[1]] if k==4 else [parents[k]]):
			var part=make(a.island,parent,k,n)
			part.position=[Vector3(0,.212,0),Vector3(0,.026,-.321),Vector3(0,.05,-.294),Vector3(0,.09,.204),Vector3(0,.065,.022)][k]
func close():
	if is_instance_valid(preview): preview.free()
	showing=-2
func inspect(a,i):
	if showing!=i:
		close()
		showing=i
		if i>=0:
			preview=make(a.island,a.cam,slot,i)
			preview.position=Vector3(0,-.21,-1.45)
			preview.scale=Vector3.ONE*[.54,.81,1.08,.38,3.2,.27][slot]
			preview.rotation.y=PI
	if i<0: return a.line("A • zdejmij","A • remove")
	var need=cost(slot,i)
	var found=a.journal.total52("secret52_")
	if found<need: return a.line("Tajemnice wysp","Island secrets")+"   %d / %d"%[found,need]
	return a.line("A • zastosuj lokalnie","A • equip locally")
func equip(a,i):
	if cost(slot,i)>a.journal.total52("secret52_"): return
	var before=a.journal.snapshot()
	a.journal.data["look52_"+str(slot)]=i
	if a.journal.commit(before):
		refresh(a)
		a.go("deep52",9)
