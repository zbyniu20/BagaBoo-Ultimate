extends RefCounted
# Grounded scenery beyond the near grips. Only the two driven assemblies move.
var root
var pair=[]
var mode=""
var base=[]
var held=[false,false]
const METAL="4e6981"
const IVORY="ffedbd"

func build(r,ink,k):
	if mode==k: return
	mode=k
	if root: root.free()
	root=Node3D.new()
	r.rack.add_child(root)
	root.position=Vector3(0,.27,-1.23)
	pair.clear()
	for i in 2:
		var s=2*i-1
		var n=Node3D.new()
		root.add_child(n)
		pair.append(n)
		var c=["5dfad3","ffac52"][i]
		var foot=Vector3(.66*s,-1.43,0)
		ink.shape(root,foot,Vector3(.64,.12,.58),METAL)
		ink.shape(root,foot+Vector3.UP*.62,Vector3(.082,1.26,.085),METAL,"pole")
		match k:
			"W","D","P":
				for side in [-1,1]:
					ink.shape(root,Vector3(.66*s+.253*side,-.04,0),Vector3(.039,1.29,.047),IVORY)
				for j in 6:
					ink.shape(root,Vector3(.66*s,-.6+j*.19,-.24),Vector3(.51,.037,.04),METAL)
				ink.shape(n,Vector3.ZERO,Vector3(.45,.37,.45),c,"box" if k=="W" else "pole")
				for h in [-1,1]: ink.shape(n,Vector3.UP*h*.16,Vector3(.49,.04,.49),IVORY,"box" if k=="W" else "pole")
			"B","T","A":
				for j in 12:
					var f=j*TAU/12
					ink.shape(n,Vector3(sin(f),cos(f),0)*.39,Vector3(.23,.07,.095),c if j else IVORY).rotation.z=-f
				for j in 3: ink.shape(n,Vector3.ZERO,Vector3(.044,.76,.048),METAL).rotation.z=j*PI/3
				ink.shape(n,Vector3.UP*.24,Vector3(.065,.41,.13),IVORY)
				ink.shape(root,Vector3(.66*s,.54,0),Vector3(.1,.18,.12),IVORY,"roof").rotation.x=PI
			"G":
				for j in 5:
					var p=Vector3(.14*(-1 if j%2 else 1),.18*j,0)
					ink.shape(n,p,Vector3(.16,.42,.12),c,"gem").rotation.z=-signf(p.x)*.86
				ink.shape(n,Vector3.UP*.34,Vector3(.056,1.,.055),IVORY,"pole")
			"C":
				ink.shape(n,Vector3(-s*.3,0,0),Vector3(.63,.09,.13),c)
				ink.shape(n,Vector3(-s*.59,0,0),Vector3(.14,.28,.18),IVORY,"pole")
			"R","V","S":
				for j in 5:
					ink.shape(n,Vector3((j-2)*.12,0,0),Vector3(.091,.39+j*.17,.09),c if j%2 else IVORY,"pole")
				ink.shape(n,Vector3.ZERO,Vector3(.72,.089,.15),METAL)
		ink.combine(n,"moving150"+k+str(i))
	ink.combine(root,"frame150"+k)

func drive(r,ink):
	var k=r.score.kind() if r.score and not r.score.dead else "A"
	build(r,ink,k)
	for i in 2:
		var n=pair[i]
		var s=i*2-1
		n.position=Vector3(s*.66,0,0)
		n.rotation=Vector3.ZERO
		n.scale=Vector3.ONE
		match k:
			"W": n.position.y=-s*r.value*.135
			"D","P":
				var amount=(r.score.count-s*r.value)/4. if k=="D" else (r.score.fill if r.score.echo==i+1 else .55)
				n.scale.y=.35+2.7*amount
				n.position.y=-.67+.18*n.scale.y
			"A","B","T": n.rotation.z=s*r.value*.61
			"G":
				n.scale.y=.2+r.score.count*.34
				n.position.y=-.5
			"C": n.rotation.z=-s*.86 if int(r.value)&(1<<i) else 0.
			"R","V","S": n.position.y=r.value*.13*s
		if r.last&(1<<i) and r.armed: n.position.z=.09

# Directional detents with a latch. A raw squeeze alone cannot activate
# the mechanism in direct manipulation mode. Release to reset the detent.
func pull(i,contact,k):
	if not contact.held: held[i]=false
	elif not held[i]:
		var d=contact.delta
		match k:
			"W","D","G": held[i]=d.y>.035
			"B","A","T": held[i]=d.x*(i*2-1)>.035
			_: held[i]=d.z>.035
	return held[i]
