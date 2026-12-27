extends "res://scripts/scenography53.gd"

# Perimeter pieces are local to the footprint already checked by moon().
func skyline(k:int,i:int,h:float):
	var top=h*.5
	var ink=["1a2e43","23473f","542938","26374b","361e37","272338"][k]
	put(0,0,0,3,h,3,ink,"pole" if k in [1,2,5] else "box")
	match k:
		0:
			for s in [-1,1]:
				put(s*.83,top+1.6,0,.19,3.8,.22,IRON,"box",s*.24)
				put(s*.42,top+1.5,0,.115,3.4,.15,IRON,"box",-s*.48)
			put(0,top+2.6,0,3.6,.24,.31,IRON)
			for s in [-1,1]: put(s*1.52,top+2.9,0,.33,.55,.31,IVORY,"pole")
		1:
			for s in [-1,1]:
				put(.79*s,top+.73,0,.72,3.8,.73,OAK,"pole",-.54*s)
				put(s*1.31,top+2.36+s*.48,0,4.2,3.6,3.7,"34594a" if i%2 else "465f40","gem")
				put(1.81*s,top+.56+s*.45,.45,.32,.72,.36,"ce8b40","gem")
		2:
			put(0,top+1.65,0,4.36,3.6,4.36,"9c4941" if i%2 else "ae8664","roof")
			put(0,top+3.68,0,.095,1.53,.1,BRASS)
			put(.58,top+4.03,0,1.18,.54,.11,IVORY,"box",.14)
			put(0,top,0,3.62,.23,3.62,IVORY,"pole")
		3:
			for j in 3:
				put(0,top+j*.78,0,3.34-j*.61,.78,3.34-j*.61,IRON)
				put(0,top+j*.78+.32,0,3.46-j*.61,.094,3.46-j*.61,BRASS)
			put(0,top+2.2,0,2.4,2.4,2.4,"477079","gem")
		4:
			put(0,top,0,3.49,.18,3.43,BRASS)
			for s in [-1,1]:
				put(1.27*s,top+1.,0,.47,2,.63,"713043")
				put(1.27*s,top+2.65,0,.87,1.56,.86,BRASS,"roof")
			put(0,top+1.62,0,3.15,.22,.52,IVORY)
		5:
			put(0,top+.61,0,3.26,1.7,3.26,IRON,"pole")
			put(0,top+2.,0,3.79,1.34,3.79,BRASS,"roof")
			disk(0,top+.21,1.54,1.,.12,IVORY)
			put(0,top+.24,1.65,.112,1.43,.12,INK,"box",i*.56)
	if i%3==0:
		for j in 3: put(0,top-1.42-.63*j,1.53,1.83,.14,.12,BRASS if j else GLASS)

func paths(spots:Array,k:int):
	for end:Vector3 in spots:
		var v=end.normalized()
		var angle=atan2(v.x,v.z)
		var count=int(end.length()-.8)
		for j in range(2,count):
			var p=v*j
			w.block(p+Vector3.UP*.002,Vector3(1.87,.022,.952),["8d7261","574635","54423c","504039","56516a","645042","577586","275159"][k] if j%3 else IRON,"box",Vector3(0,angle,0))
		for s in [-1,1]:
			var p=v*(count+1.)*.5+v.cross(Vector3.UP)*s*.987
			w.block(p+Vector3.UP*.014,Vector3(.048,.028,count-2),BRASS,"box",Vector3(0,angle,0))

func isle(k:int,j:int):
	var h=2.65+2.7*absf(sin(k+j))
	match k:
		0,6:
			for n in 4:
				put((n-1.5)*.81,h*.4,0,1.16,h*(1.6-.42*absf(n-1.5)),1.29,["70a7b5","c1dacc","648998","59818a"][n] if k==6 else ["c3aa89","e6ce9c","ada993","908475"][n],"roof" if k==6 else "box",.24*(n-1.5))
			if k==6: put(0,h,0,.63,1.12,.62,"97ceca","gem")
		1:
			A.tree(w,base,1,j)
			for s in [-1,1]: put(s*1.21,3.9,0,3.4,2.76,3.54,"476044","gem",s*.45)
		2:
			put(0,h*.5,0,1.81,h,1.81,IVORY,"pole")
			for y in [.31,.73]: put(0,h*y,0,1.85,h*.21,1.85,"9a4239","pole")
			put(0,h,0,2.56,.21,2.56,INK,"pole")
			put(0,h+.66,0,1.35,1.17,1.35,BONE,"pole")
			put(0,h+1.64,0,2.26,1.,2.26,INK,"roof")
		3:
			for s in [-1,1]:
				put(.65*s,h*.5,0,1.12,h+s,1.12,"542933","pole")
				for n in 3: put(.65*s,h+.5*s-.34*n,0,1.25,.126,1.25,"ce6239" if n==1 else INK,"pole")
		4:
			for s in [-1,1]: put(1.51*s,h*.5,0,.41,h,.47,IRON)
			arch(0,h,0,1.51,1.91,.37,.45,IRON,9)
			put(0,h-.23,0,.084,3.98,.09,BRASS)
			put(0,h-1.71,0,1.7,1.75,1.7,BRASS,"roof")
			put(0,h-2.53,0,.42,.49,.42,IVORY,"gem")
		5:
			put(0,h*.5,0,1.17,h,1.17,INK,"pole")
			cogs(0,h,0,1.54,12,j*.51,BRASS)
		7:
			put(0,h*.48,0,.164,h,.164,OAK)
			put(0,h*.92,0,4.07,.15,.16,OAK)
			for s in [-1,1]:
				put(s*.89,h*.61,0,1.59,h*.57,.15,IVORY if s>0 else "a24b44","box",-.12*s)
				put(s*1.23,.54,0,2.87,.81,1.46,IRON,"box",s*.24)

func gallery(radius:float,y:float,theme:int):
	# A high spectator gallery outside the play envelope.
	var c=["40556b","35594f","89414b","344061","66263e","785137"][theme%6]
	for j in 7:
		var x=(j-3)*radius*.272
		put(x,y+1.01,0,radius*.263,2.23,.42,c)
		arch(x,y+1.83,.12,radius*.131,1.13,.14,.46,BRASS,6)
		put(x,y+1.12,.24,1.89,1.71,.12,DARK)
		for s in [-1,1]:
			put(x+s*.46,y+.61,.36,.71,.64,.19,IRON if theme%2==0 else "954536","gem")
			put(x+s*.46,y+.36,.49,.72,.13,.51,OAK)
		put(x,y+.21,.47,radius*.27,.17,.73,BRASS)

func portal_trim(site:int):
	var col=["977455","405674","47757b","954754","377778","874c47","964531","5c416d","806448","36425d"][site]
	for s in [-1,1]:
		put(1.34*s,1.23,0,.182,2.46,.232,col)
		for y in [.37,2.29]: put(1.34*s,y,0,.22,.11,.25,BRASS)
	put(0,2.63,0,2.86,.19,.25,INK)
	# Distinct lintels on both sides. Lowest visible edge remains above 2.5 m.
	match site:
		0,5:
			for j in 9: put((j-4)*.26,2.87,0,.207,.28,.234,IVORY if j%3==site%3 else col,"box",0. if site==0 else .19)
		1,9:
			for j in 7: put((j-3)*.286,2.92,0,.155,.38 if site==1 else .27+.34*absf(cos(j)),.244,col if j%2 else IRON)
		2:
			for t in [0.,PI/2]: put(0,2.99,0,.159,.59,.22,"b4d7c6","box",t)
		3,8:
			for j in 11: put((j-5)*.241,2.78,0,.242,.35,.224,col if j%2 else IVORY,"gem" if site==3 else "box")
		4,7:
			arch(0,2.68,0,1.27,.63,.162,.26,col)
			for n in 3: disk((n-1)*.39,2.86,0,.12 if site==4 else .06,.249,IVORY)
		6:
			for s in [-1,1]:
				for i in 4: put(s*(.19+.26*i),2.9,0,.13,.39,.255,col,"box",-.43*s)

func garage():
	# Layered enamel canopy, brass ribs and twin service signs above clearance.
	put(0,2.95,2.55,9.35,.5,6,INK)
	for y in [2.78,3.15]:
		put(0,y,2.55,9.49,.065,6.1,"54adad" if y<3 else BRASS)
	for j in 9:
		put(j-4,2.68,2.55,.139,.105,5.93,IRON)
		if j%2: put(j-4,2.612,2.55,.087,.032,3.78,BONE)
	for s in [-1,1]:
		for y in [.47,1.76,2.47]:
			put(s*4.4,y,5.4,.4,.102,.41,BRASS)
		put(s*4.4,1.36,5.4,.31,2.72,.31,IRON)
		put(s*4.4,1.31,5.56,.082,1.41,.054,"54adad")
		put(s*4.4,.33,5.4,.524,.66,.5,"7a3832")
		for n in 3:
			put(s*(2.85+.22*n),3.49-.094*n,2.55,.122,.68-.18*n,6.21,"794039")
	for j in 2:
		var frame=get_script().new(w,Vector3(0,0,5.64 if j==0 else -.54),j*PI)
		frame.disk(0,3.51,0,.965,.16,BRASS)
		frame.disk(0,3.51,.1,.821,.092,INK)
		for s in [-1,1]:
			for n in 3:
				frame.put(s*(1.93-.21*n),3.79-.19*n,.01,2.35-.31*n,.109,.13,IVORY if n==0 else BRASS)
			frame.put(.21*s,3.63,.18,.211,1.06,.08,"7fc9bd","box",-.61*s)
			frame.disk(s*.35,3.12,.18,.12,.073,BONE)
		frame.put(0,3.27,.18,.86,.104,.09,IVORY)

func halls(public_market:bool):
	if public_market:
		for i in 4:
			var z=2.4-1.86*i
			var fabric=["98465c","376555","b3613e","405678"][i]
			for j in 7:
				var x=1.48+.419*j
				put(x,2.45+(x-2.74)*.202,z+.91,.424,.318,.074,IVORY if j%2 else fabric,"box",.2)
				put(1.19,2.1,z+.24*(j-3),.084,.247,.25,IVORY if j%2 else fabric,"gem")
			for s in [-1,1]:
				put(1.49,1.59,z+s*.79,.096,1.23,.098,BRASS,"pole")
				put(1.49,1.14,z+s*.79,.151,.093,.162,IVORY,"pole")
			for j in 6: put(1.5,.51,z+(j-2.5)*.28,.071,.76,.26,fabric if j%2 else OAK)
		for z in [-6,-3,0,3,5.8]:
			arch(0,5.12,z,5.,1.43,.197,.26,IRON,12)
			for s in [-1,1]: put(s*4.97,4.52,z,.17,1.45,.17,BRASS)
		for i in 9: put(i-4,6.5-.061*(i-4)*(i-4),-.14,.115,.11,12.18,IRON)
	else:
		for s in [-1,1]:
			for j in 5:
				var x=(j-2)*1.95
				for u in [-.71,0.,.71]: put(x+u,2.81,5.253*s,.052,1.15,.058,IRON)
				put(x,2.25,5.216*s,1.61,.083,.167,BRASS)
				put(x,3.25,5.253*s,1.49,.052,.059,IRON)
			for j in 5:
				var z=(j-2)*2.21
				put(s*3.4,3.69,z,3.16,.19,.188,OAK)
				put(s*1.94,3.66,z,.124,.2,.26,BRASS)
		for j in 3:
			var z=2.9*(j-1)
			put(0,3.63,z,1.48,.21,.467,INK)
			put(0,3.493,z,1.35,.071,.38,IVORY)
			for s in [-1,1]: put(.56*s,3.54,z,.083,.196,.48,BRASS)

func pier(kind:int):
	# A fan, a scalloped canopy and a wheel distinguish the three throwing lanes.
	for s in [-1,1]:
		for j in 5:
			var z=.125-2.35*j
			put(s*3.55,3.8,z,.18,.17,2.38,OAK)
			for f in [-1,1]:
				put(s*3.55,3.48,z+.72*f,.13,.14,1.14,BRASS,"box",0.,-.64*f)
		for y in [.31,1.74]: put(2.4*s,y,-8.51,4.11,.07,.17,BRASS)
		for n in 7: put(s*(.55+n*.56),.98,-8.51,.49,1.26,.12,IRON if n%2 else INK)
	match kind:
		0:
			for n in 15:
				var a=(n-7)*.213
				put(2.64*sin(a),2.01+2.64*cos(a),-9.57,.31,1.24,.15,"c05d47" if n%2 else IVORY,"box",-a)
		1:
			for n in 17:
				var x=(n-8)*.48
				disk(x,4.37,-9.41,.24,.14,IVORY if n%2 else "4072a4")
				put(x,4.71,-9.41,.48,.69,.14,IVORY if n%2 else "4072a4")
		2:
			cogs(0,3.59,-9.58,1.8,20,.17,BRASS)
			for s in [-1,1]: cogs(s*2.7,2.87,-9.56,.94,12,.32,IRON)

func episode(chapter:int):
	for j in 4:
		var z=2.-8*j
		if chapter==1:
			arch(0,3.92,z,7.89,1.61,.21,.24,BRASS,16)
			for s in [-1,1]:
				put(s*5.92,4.48,z,.12,2.32,.19,IRON,"box",s*.86)
				put(s*5.92,5.08,z,3.59,.07,.14,IVORY)
		elif chapter==2:
			for s in [-1,1]:
				put(s*7.,5.46,z,3.39,.31,.38,IRON,"box",s*.33)
				for k in 4:
					put(s*(5.78+.54*k),4.68+.187*k,z,.16,1.06,.31,"4d938a" if k%2 else BRASS,"roof",PI)
		else:
			for s in [-1,1]:
				put(s*8.15,4.28,z,1.12,.18,1.12,IVORY,"pole")
				for k in 3: put(s*8.15,1.5+.23*k,z,.85,.11,.85,OAK,"pole")
				put(s*8.15,4.91,z,.84,1.,.84,"cf8a46","gem")
	for s in [-1,1]:
		for j in 2: put(s*(7.58+.35*j),.032,-10,.089,.023,29.3,BRASS if j==1 else IRON)
