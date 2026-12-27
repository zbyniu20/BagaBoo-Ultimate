extends RefCounted
# Reuse the operator rig and its shared LOD meshes in both types of arena.
const DYES=["833347","256889","633b92","227762"]
const FIRE=["ffac48","41f5e1","ff6579","d5ff86"]
const SKILLS=["Burst|Zryw","Sonar|Sonar","Glide|Ślizg","Second wind|Drugi oddech"]
var loose=[]
var elapsed=0.
func build(a,land,r,form):
	var m=a.crew.model(r.id,false)
	m.root.reparent(land,false)
	m.tag.hide()
	m.beast=r.beast
	m.code=r.code
	m.mask=r.mask
	m.first=true
	m.head.position.y=1.53
	m.chest.position.y=1.004
	if not r.beast:
		a.crew.dress(m,r.look)
		return m
	var ink=a.island
	var shade=DYES[r.code&3]
	var glow=FIRE[(r.code>>4)&3]
	var horns=(r.code>>2)&3
	for part in m.parts: part.material_override=a.crew.material(shade,0,true)
	var crown=Node3D.new()
	m.head.add_child(crown)
	var bib=Node3D.new()
	m.chest.add_child(bib)
	for s in [-1,1]:
		for j in 6:
			var u=j/5.
			var x=[.24+.12*sin(PI*u),.22+.24*u,.22+.04*u,.24+.11*sin(4*u)][horns]
			var y=[.14+.38*u,.18+.14*u*u,.12+.46*u,.13+.32*u][horns]
			var size=.132-.079*u
			ink.shape(crown,Vector3(s*x,y,-.04+.06*u),Vector3(size,.134,size),glow if j in [2,5] else "301e43","pole").rotation.z=s*[.74*(u*2-1),-1.08,-.14,u*2-1][horns]
		for j in 4:
			ink.shape(bib,Vector3(s*(.19+j*.063),.17,.04),Vector3(.14,.28+.035*((form+j)%4),.18),glow if j==2 else "251b39","roof").rotation.z=-s*(.22+j*.31)
		for j in 3:
			ink.shape(bib,Vector3(s*.088,.086-.065*j,-.238),Vector3(.192,.031,.047),glow,"gem").rotation.z=s*.48
		ink.shape(crown,Vector3(s*.128,.089,-.238),Vector3(.21,.045,.065),glow,"gem").rotation.z=s*.34
		ink.shape(crown,Vector3(s*.106,-.128,-.302),Vector3(.051,.125,.061),"fff1cf","roof").rotation.x=PI
	ink.shape(crown,Vector3(0,.177,-.234),Vector3(.068,.086,.041),glow).rotation.z=PI*.25
	ink.combine(crown,"diadem85%d"%((r.code>>2)&15))
	ink.combine(bib,"bib85%d"%((form%4)*4+((r.code>>4)&3)))
	m.trim=[crown,bib]
	return m

func release_piece(land,m,k):
	if loose.size()>=8: return
	var group=Node3D.new()
	land.add_child(group)
	var src=[m.head] if k==2 else [m.arms[k],m.elbows[k],m.palms[k]]
	group.global_position=src[0].global_position
	for part in src:
		var bit=MeshInstance3D.new()
		group.add_child(bit)
		bit.mesh=part.mesh
		bit.material_override=part.material_override
		bit.cast_shadow=0
		bit.global_transform=part.global_transform
	var sign_x=1 if k!=0 else -1
	loose.append([group,group.position,Vector3(-sign_x*1.65,2.1,1.14).rotated(Vector3.UP,m.root.rotation.y),0.,sign_x])
func animate(dt,enabled):
	elapsed+=dt
	for i in range(loose.size()-1,-1,-1):
		var item=loose[i]
		item[3]+=dt
		var t=item[3]
		if not enabled or t>=.68:
			item[0].free()
			loose.remove_at(i)
			continue
		item[0].position=item[1]+item[2]*t+Vector3.DOWN*6.4*t*t
		item[0].rotation=Vector3(t*3.,t*.6,t*item[4]*4.3)
		item[0].scale=Vector3.ONE*(1.-smoothstep(.42,.68,t))
func draw(a,v,r,m,holder,enabled,dt):
	var pos=r.pos
	if holder: pos=holder.hands[holder.claw-1]-Vector3.UP*1.04
	if r.mask>=3: pos.y-=.53
	var f=1. if m.first or m.root.position.distance_squared_to(pos)>9 else 1.-exp(-18.*dt)
	m.root.position=m.root.position.lerp(pos,f)
	var dist=pos.distance_squared_to(v.pos)
	m.root.visible=dist<1024.
	var changed=r.mask&~m.mask
	m.mask=r.mask
	if not m.root.visible:
		m.first=true
		return
	if enabled and not m.first and dist<100:
		for k in 3:
			if changed&(1<<k): release_piece(v.land,m,k)
	if not r.beast: a.crew.dress(m,r.look)
	else:
		for n in m.trim: n.visible=dist<225.
	a.crew.set_distance(m,dist)
	if not m.first and dist>144 and (Engine.get_physics_frames()+r.id)%3 and not changed and m.enabled==enabled: return
	m.enabled=enabled
	m.first=false
	m.root.scale=Vector3.ONE*(1.31 if r.beast else 1.)
	if dist>.001: m.root.rotation.y=atan2(pos.x-v.pos.x,pos.z-v.pos.z)
	var wave=sin(elapsed*3.1+r.id)
	m.chest.rotation.z=lerpf(m.chest.rotation.z,.24 if holder else 0.,f)
	m.head.rotation.z=m.chest.rotation.z+.022*wave
	m.head.position.y=1.53+.011*wave
	m.head.visible=not enabled or not r.mask&4
	for j in 2:
		var visible=not enabled or not r.mask&(1<<j)
		for segment in [m.arms[j],m.elbows[j],m.palms[j]]: segment.visible=visible
		if not visible: continue
		var target=m.root.basis.inverse()*(r.hands[j]-r.pos)
		var shoulder=m.chest.position+Vector3(.303*(j*2-1),.179,0)
		target=shoulder+(target-shoulder).limit_length(1.06)
		m.palms[j].position=m.palms[j].position.lerp(target,f)
		a.crew.solve_arm(m,j)
	a.crew.flex80(m,r.curl,dist)
