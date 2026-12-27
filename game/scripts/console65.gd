extends RefCounted
# Driver instruments only. All motion, collision and controls stay with Tide.
const DARK="10172b"
const STEEL="40536b"
const CREAM="fff0c9"
const AMBER="ffad4d"
const MINT="45f5e1"
var wheel:Node3D
var needle:Node3D

func build(dash,ink):
	var shell=Node3D.new()
	dash.add_child(shell)
	ink.shape(shell,Vector3(0,.935,-.781),Vector3(1.63,.244,.572),DARK)
	ink.shape(shell,Vector3(0,1.012,-.496),Vector3(1.58,.017,.024),MINT)
	ink.shape(shell,Vector3(0,1.038,-.458),Vector3(1.59,.094,.084),"36304a")
	for s in [-1,1]:
		ink.shape(shell,Vector3(s*.808,1.415,-.841),Vector3(.059,.926,.083),DARK).rotation.x=.37
		ink.shape(shell,Vector3(s*.78,1.415,-.812),Vector3(.013,.931,.014),STEEL).rotation.x=.37
		for i in 4:
			ink.shape(shell,Vector3(s*.561,.884+.021*i,-.482),Vector3(.209,.011,.029),STEEL)
	ink.shape(shell,Vector3(0,1.082,-.817),Vector3(.748,.196,.225),DARK,"gem")
	for s in [-1,1]:
		var origin=Vector3(s*.132,1.108,-.683)
		for j in 3:
			var r=[.242,.225,.208][j]
			ink.shape(shell,origin+Vector3.BACK*(.014*j),Vector3(r,.024,r),[STEEL,AMBER,DARK][j],"pole").rotation.x=PI*.5
		for i in 19:
			var angle=-2.28+i*.251
			var p=origin+Vector3(sin(angle)*.086,cos(angle)*.086,.043)
			ink.shape(shell,p,Vector3(.006,.019 if i%3==0 else .009,.006),CREAM if i<15 else "ff4743").rotation.z=-angle
		ink.shape(shell,origin+Vector3.BACK*.057,Vector3(.021,.021,.017),MINT,"gem")
		if s<0:
			ink.shape(shell,origin+Vector3(.022,.028,.052),Vector3(.008,.08,.008),AMBER).rotation.z=-.66
		else:
			needle=Node3D.new()
			dash.add_child(needle)
			needle.position=origin+Vector3.BACK*.052
			ink.shape(needle,Vector3.UP*.036,Vector3(.008,.083,.005),AMBER)
	# Interior door inserts, grab rails, rear-view housing and shifter share the dash draw.
	for s in [-1,1]:
		ink.shape(shell,Vector3(.82*s,.71,.12),Vector3(.085,.61,1.57),DARK)
		ink.shape(shell,Vector3(.762*s,.939,.1),Vector3(.027,.043,1.33),STEEL)
		ink.shape(shell,Vector3(.74*s,.822,-.22),Vector3(.038,.037,.24),MINT)
		ink.shape(shell,Vector3(.795*s,1.37,.66),Vector3(.103,.922,.135),DARK)
	ink.shape(shell,Vector3(.41,.598,-.128),Vector3(.184,.19,.53),DARK)
	ink.shape(shell,Vector3(.41,.754,-.234),Vector3(.037,.184,.037),STEEL,"pole")
	ink.shape(shell,Vector3(.41,.858,-.234),Vector3(.084,.092,.084),AMBER,"gem")
	ink.shape(shell,Vector3(.52,1.847,-.80),Vector3(.29,.094,.035),DARK)
	ink.shape(shell,Vector3(.52,1.847,-.777),Vector3(.259,.069,.008),"58768b")
	ink.combine(shell,"dash92")
	var tilt=Node3D.new()
	dash.add_child(tilt)
	tilt.position=Vector3(0,.964,-.354)
	tilt.rotation.x=-.39
	wheel=Node3D.new()
	tilt.add_child(wheel)
	for i in 30:
		var theta=i*TAU/30.
		ink.shape(wheel,Vector3(sin(theta),cos(theta),0)*.202,Vector3(.047,.031,.034),AMBER if i==0 else MINT if i in [2,13,17,28] else "394760").rotation.z=-theta
	for a in [1.71,PI,TAU-1.71]:
		ink.shape(wheel,Vector3(sin(a),cos(a),0)*.124,Vector3(.043,.144,.021),STEEL).rotation.z=-a
	for k in 3:
		var width=[.139,.103,.071][k]
		ink.shape(wheel,Vector3.BACK*.012*k,Vector3(width,.027,width),[DARK,AMBER,DARK][k],"pole").rotation.x=PI*.5
	ink.shape(wheel,Vector3.BACK*.041,Vector3(.031,.031,.011),MINT).rotation.z=PI*.25
	ink.combine(wheel,"wheel65")

func sample(speed:float,axis:float,dt:float):
	wheel.rotation.z=lerpf(wheel.rotation.z,-axis*1.12,1.-exp(-dt*12.))
	needle.rotation.z=2.28-4.52*minf(1.,absf(speed)/13.4)
