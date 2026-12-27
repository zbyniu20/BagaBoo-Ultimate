extends RefCounted

const DYES:=["11687c","72bdff","37eed1","ff6162","ce9bff","fb90c4","ffbf57","fff6ac"]
var avatar:Dictionary
var style:=-1
var glints:=[]
var ink
var frame:Node3D
var next:=0.

func build(w,journal,defer_bake:=false):
	ink=w.ink
	# Cabinets at the rear of the platform, away from the seven booths.
	for s in [-1,1]:
		var origin:=Vector3(s*2.35,.86,2.77)
		w.block(origin,Vector3(3.47,1.92,.17),"11162b")
		for h in [-.73,0.,.75]:
			w.block(origin+Vector3(0,h,-.26),Vector3(3.47,.062,.64),"c57947")
		for j in 3:
			var id:int=j+(3 if s>0 else 0)
			var pos:=origin+Vector3(j-1,0,-.3)
			var won:bool=journal.has("boss"+str(id*5+4))
			var tint:String=DYES[id+1] if won else "293849"
			w.block(pos+Vector3.UP*.15,Vector3(.38,.17,.38),tint,"pole")
			w.block(pos+Vector3.UP*.4,Vector3(.35,.38,.35),tint,"roof",Vector3(PI,0,0))
			if won:
				var jewel=ink.shape(w,pos+Vector3.UP*.59,Vector3.ONE*.15,"fff6ac","gem")
				glints.append(jewel)
			if journal.total("bridge")>id:
				w.block(pos+Vector3.DOWN*.41,Vector3(.29,.56,.29),DYES[id+1],"gem")
		for j in mini(5,int(journal.data.get("shelter",0))):
			w.block(origin+Vector3((j-2)*.49,1.1,0),Vector3(.32,.23,.3),"37eed1","roof")
	if journal.has("lighthouse"):
		w.block(Vector3(0,.84,2.8),Vector3(.41,1.7,.41),"ff6162","pole")
		w.block(Vector3(0,1.8,2.8),Vector3.ONE*.42,"fff6ac","gem")
	if not defer_bake: w.bake()

func animate(time:float,quiet:bool):
	if time<next: return
	next=time+.05
	if quiet: return
	for i in glints.size():
		glints[i].position.y=1.45+.055*sin(time*2+i)
		glints[i].rotation.y=time

func open(_world,crew,rig,id:=0,admin:=false):
	avatar=crew.model(id,admin)
	crew.outfit(avatar)
	# The reflected left controller drives the anatomical right hand and vice versa.
	avatar.palms.reverse()
	avatar.root.reparent(rig,false)
	avatar.tag.hide()
	avatar.root.position=Vector3(0,0,-1.85)
	frame=Node3D.new()
	rig.add_child(frame)
	for s in [-1,1]:
		ink.shape(frame,Vector3(s*.95,1.27,-2.51),Vector3(.05,2.55,.05),"ffbf57")
	ink.shape(frame,Vector3(0,1.24,-2.58),Vector3(1.95,2.6,.06),"11162b")

func close():
	if is_instance_valid(frame): frame.free()
	if not avatar.is_empty(): avatar.root.free()
	avatar={}
	style=-1

func reflect(crew,cam,controllers,valid,code:int,offset:=0.,dt:=.011111,tracking=null):
	if avatar.is_empty(): return
	if style!=code:
		style=code
		crew.dress(avatar,code)
	avatar.root.position.y=-offset
	var head:Vector3=cam.position+Vector3.UP*offset
	avatar.head.position=head*Vector3(1,1,-1)
	avatar.head.rotation=Vector3(cam.rotation.x,PI-cam.rotation.y,-cam.rotation.z)
	var pose=avatar.pose_solver
	var tips:=[]
	for i in 2:
		var hand=avatar.palms[i]
		hand.visible=valid[i]
		tips.append(controllers[i]+Vector3.UP*offset if valid[i] else Vector3.ZERO)
		if valid[i]: hand.position=tips[i]*Vector3(1,1,-1)
		if tracking and valid[i]:
			var h=tracking.ports[i]
			var proxy=hand.get_node_or_null("FingerJoints66")
			if h.control and h.optical:
				if not proxy:
					proxy=h.mount(hand)
					hand.set_meta("stock_mesh66",hand.mesh)
					var pad=SphereMesh.new()
					pad.radius=.047
					pad.height=.05
					pad.radial_segments=10
					pad.rings=4
					hand.set_meta("pad66",pad)
				if hand.mesh!=hand.get_meta("pad66"): hand.mesh=hand.get_meta("pad66")
				hand.basis=crew.MIRROR*h.basis*crew.MIRROR
				proxy.basis=crew.MIRROR
				proxy.show()
				h.articulated(proxy)
			elif proxy:
				proxy.hide()
				hand.mesh=hand.get_meta("stock_mesh66")
				hand.basis=Basis.IDENTITY
	if not tracking or (tracking.body_enabled and tracking.allowed): pose.read_source(dt,head)
	elif pose.source: pose.clear_source()
	pose.update(head,cam.rotation.y,tips,valid,Vector3.ZERO,dt)
	crew.apply_pose(avatar,pose,valid,true)
