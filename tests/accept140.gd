extends "signal120.gd"
const J=preload("res://scripts/journal.gd")
const Pose=preload("res://scripts/body_pose.gd")
const Hand=preload("res://scripts/grip136.gd")
const Port=preload("res://scripts/harbor135.gd")

func contacts():
	var errors=[]
	var jumps=[]
	for tool in 12:
		for height in [1.12,1.66]:
			for reach in [.42,.60,.85]:
				for h in [0,1]:
					for rate in [60,72,90,120]:
						var arm=Pose.new()
						var contact=Hand.new()
						var dt=1./rate
						var head=Vector3.UP*height
						var side=2*h-1
						var target=Vector3(.22*side,height-.31,-reach)
						var raw=target+Vector3.RIGHT*.026*side
						var previous=Vector3.ZERO
						var largest=0.
						var worst=0.
						for frame in rate:
							var seen=frame<rate/2 or frame>=rate*2/3
							var p=contact.update(tool,raw,target,1.,seen,dt)
							var input=[Vector3(-.2,height-.27,-.32),Vector3(.2,height-.27,-.32)]
							input[h]=p
							var valid=[true,true]
							valid[h]=seen
							arm.update(head,0.,input,valid,Vector3.ZERO,dt,height<1.3)
							if frame: largest=maxf(largest,previous.distance_to(arm.elbows[h]))
							previous=arm.elbows[h]
							if seen and frame>=rate*.9: worst=maxf(worst,p.distance_to(target))
							if not seen and p!=raw: ck(false,"stale palm")
						errors.append(worst*1000.)
						jumps.append(largest*1000.)
						ck(previous.is_finite() and largest<=2.36*dt and worst<.002 and contact.update(tool,raw,target,0.,false,dt)==raw,"recovery")
						var curl=Hand.fingers(tool,1.,.32)
						ck(curl.x>0 and curl.y>0 and curl.x<=1 and curl.y<=1,"curl")
	errors.sort()
	jumps.sort()
	print("GRIP140 ",[errors.size(),errors[547],errors[-1],jumps[547],jumps[-1]])
func corrupt(path,body):
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(body)
	f.close()
func files():
	for k in 4:
		for moment in 5:
			var path="user://fault140-"+str(randi())
			var j=J.new(path)
			var coins=1350+90*k
			j.data.garage=[63,4,5,coins,7,2]
			j.data["grid109_1"]=[0,1,3,0][k]
			if k==3:
				j.data["power135_1"]=599
				j.data["outcome109_1"]=4
				j.data.marks["outcome109_1_4"]=true
			if k>0: j.data["relay125_5_1"]=1
			ck(j.save() and j.save(),"two generations")
			var copy=j.data.duplicate(true)
			copy.garage[3]+=90
			match moment:
				0: corrupt(path+".new","{")
				1: corrupt(path+".new",JSON.stringify(copy))
				2:
					DirAccess.rename_absolute(path,path+".bak")
					corrupt(path+".new","{")
				3: corrupt(path,"{")
				4:
					copy["power135_1"]=-1
					corrupt(path,JSON.stringify(copy))
			var read=J.new(path)
			ck(read.data.garage[3]==coins and read.has("outcome109_1_4")==(k==3) and read.data.grid109_1==j.data.grid109_1 and read.save(),"recover "+str([k,moment]))
	print("FAULT140 20")
func screens():
	var count=0
	var max_bounds=Vector2.ZERO
	for language in 8:
		a.apply_language(language)
		w.open(a)
		for large in [true,false]:
			a.journal.data.large_captions101=large
			var items=[]
			for i in 6: items.append(a.world_title138(i))
			for i in 3:
				for choice in Port.CHOICE[i]: items.append(w.localize(choice))
				for outcome in Port.ENDS[i]: items.append(w.localize(outcome))
			items.append_array([w.localize("Grip and release|Chwyć i puść"),w.localize("Last clue|Ostatni trop"),w.localize("Show gesture|Pokaż gest")])
			for item in items:
				w.caption(a,item)
				var bounds=w.caption_back.mesh.size
				max_bounds=max_bounds.max(bounds)
				ck(bounds.x<1.14 and bounds.y<.46 and not w.hud.text.is_empty(),"layout "+str([language,item]))
				count+=1
		w.close(a)
	print("LAYOUT140 ",[count,max_bounds])
	a.apply_language(0)
	w.open(a)
	ck(w.rows.size()==29,"shortcuts")
	w.cur=28
	w.choose(a)
	ck(a.instrument!=null and a.instrument.demo,"demo")
	a.enter(-1)
	a.journal.data["relay125_15_2"]=1
	w.open(a)
	ck(w.resume138==15 and "→" in w.help138(a),"clue")
	w.cur=26
	w.choose(a)
	ck(a.instrument and a.instrument.id==15,"resume")
	a.enter(-1)

func run():
	seed(140)
	fixture()
	contacts()
	files()
	screens()
	await clean()
	print("ACCEPT140 ",checks-failed,"/",checks)
	quit(int(failed>0))
