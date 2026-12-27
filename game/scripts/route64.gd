extends "res://scripts/scenography53.gd"
const P=preload("res://scripts/props64.gd")
# Route identities follow Atlas.PATHS, including the six return routes.
const SIGNS=["Bell","Coil","Lantern","Reel","Horn","Leaves","Pear","Spool","Leaves","Parcel","Pipes","Rosette","Bell","Masque","Rosette","Coil","Codex","Parcel","Sand","Coil","Masque","Lantern","Masque","Spool","Reel","Valve","Pipes","Chronos","Compass","Sand","Lantern","Masque","Rosette","Codex","Masque","Chronos"]
func post(id:int):
	var pieces=[]
	var key:String=SIGNS[id]
	var warm=["5c8596","506835","913d43","395975","86274a","845434"][w.region]
	for s in [-1,1]:
		var x=s*2.15
		var height=2.17 if id not in [11,14,24,27,35] else 1.93
		if w.region==1: height=1.93
		var q=Vector3(x,height,-1.89)
		pieces.append(P.place(q,.69 if id!=20 else .96,-s*.28,s*.12 if id in [6,7,13,20,23,31] else 0.))
		put(x,height,-2.16,.41,.13,.68,BRASS)
		put(s*2.31,.27,-2.36,.63,.54,.54,INK,"pole")
		put(s*2.31,.535,-2.36,.69,.058,.61,BRASS,"pole")
		for n in 3: put(s*2.31,.64+.1*n,-2.36,.37,.056,.39,warm,"pole")
	P.repeat(w,key,pieces)
	match id:
		1,4,30:
			for z in [-3.35,-5.27]:
				for s in [-1,1]:
					put(s*1.67,3.55,z,.15,1.52,.16,IRON)
					for i in 4: put(s*1.67,3.17+i*.107,z,.27,.069,.27,IVORY,"pole")
				arch(0,3.27,z,1.67,-.49 if id==1 else 1.09,.046,.054,BRASS)
			if id==4:
				for n in 9:
					var t=n*TAU/9
					A.rod(w,Vector3(0,3.61,-3.39),Vector3(1.05*sin(t),3.61+.82*cos(t),-3.98),.067,IRON)
			if id==30:
				for s in [-1,1]: put(s*1.42,3.46,-5.2,.19,.16,6.41,BRASS)
		2,10,32:
			var s=1 if id==10 else -1
			for i in 2:
				put(s*(2.03+1.62*i),2.71,-3.65,.145,5.63,.19,IRON)
				put(s*(2.03+1.62*i),1.51,-3.49,.051,2.77,.08,BRASS)
			for y in [.52,3.04]: put(s*2.84,y,-3.62,2.11,.16,1.64,warm)
			for i in 10: put(s*(2.13+i*.16),1.11,-2.96,.144,1.16,.089,warm)
			if id==10: put(s*3.49,3.87,-3.31,.58,.85,.58,BRASS)
			if id==32:
				for j in 3: disk(-2.39-j*.48,1.4,-2.87,.053,.054,IVORY)
		3,15,19:
			for s in [-1,1]:
				var x=s*2.97
				put(x,1.34,-3.27,1.08,2.68,.64,IRON)
				for k in 6:
					put(x,1.25-.134*k,-2.91,.73,.053,.13,BRASS)
				disk(x,1.99,-2.88,.41,.17,IVORY)
				put(x,1.99,-2.76,.054,.66,.056,DARK,"box",s*.43)
				if id==15: P.show_piece(w,"Codex",Vector3(x,1.02,-2.76),.81,-s*.16)
				if id==19:
					for k in 4: put(x+.177*s*k,2.9+.097*k,-3.2,.109,.92,.19,BRASS,"pole")
		5,6,8,9,31:
			var leaves=[]
			for s in [-1,1]:
				for i in 6:
					var h=2.53+.54*sin(i*1.15+id)
					leaves.append(P.place(Vector3(s*(2.24+.121*i),h,-2.56-i*.52),1.05,i*.583,s*.3))
				if id==5 or id==31:
					for i in 4: put(s*(2.35+.19*i),.71,-2.21,.17,2.13,.14,OAK,"pole",s*(.35+.096*i))
				if id==6 or id==9:
					for n in 3:
						var x=s*(2.14+n*.51)
						put(x,.37,-2.61,.48,.73,.53,OAK)
						put(x,.73,-2.61,.5,.054,.561,BRASS)
						P.show_piece(w,"Pear",Vector3(x,.99,-2.6),.54)
			if id==8:
				for j in 5:
					var z=-2.7-1.22*j
					arch(0,2.49,z,2.34,1.81,.101,.121,IRON,9)
					for s in [-1,1]: put(s*2.33,1.27,z,.096,2.64,.098,IRON)
				for x in [-1.52,0.,1.52]: put(x,4.27-.18*x*x,-5.1,.092,.11,5.28,BRASS)
			P.repeat(w,"Leaves",leaves,16.)
		7:
			for i in 10:
				var ang=i*.61
				A.rod(w,Vector3(-1.77,3.05,-2.22),Vector3(-1.77+1.15*cos(ang),3.05+.97*sin(ang),-2.27),.019,IVORY)
			for r in [.43,.76,1.02]: A.arc(w,Vector3(-1.77,3.05,-2.26),r,10,IVORY,.022)
		11,14,28:
			var hub=Vector3(0,4.19,-4.88)
			var radius=1.45 if id==28 else 2.33
			A.arc(w,hub,radius,32,BRASS,.094)
			for i in 10:
				var a=i*TAU/10
				var p=hub+Vector3(sin(a),cos(a),0)*radius
				A.rod(w,hub,p,.046,IRON)
				if p.y<2.8 and absf(p.x)<1.9: continue
				w.block(p,Vector3(.51,.32,.54),IVORY if i%2 else warm,"gem" if id!=14 else "box")
				if id==11: w.block(p+Vector3.DOWN*.49,Vector3(.04,1.,.04),BRASS)
		12,16,17,33:
			for s in [-1,1]:
				var x=s*3.23
				put(x,1.45,-3.87,1.81,2.89,.52,OAK)
				for n in 5:
					for j in 3:
						var q=x+(j-1)*.551
						var y=.42+n*.51
						put(q,y,-3.58,.5,.461,.11,warm if (j+n)%2 else INK)
						put(q,y,-3.505,.248,.082,.054,IVORY if id==17 else BRASS)
				if id==12: P.show_piece(w,"Rosette",Vector3(x,2.81,-3.43),.91)
				if id==33: P.show_piece(w,"Codex",Vector3(x,1.5,-3.4),1.64,-s*.24)
		18:
			for s in [-1,1]:
				window(s*3.07,1.69,-3.05,.84,2.31,"43748c")
				for j in 5: put(s*(2.43+j*.28),1.8+.55*sin(j*3),-2.91,.032,.88,.033,"97c3c4","box",-.12)
		13,20,21,22,23,24,34:
			for s in [-1,1]:
				var x=s*2.92
				for i in 7:
					var xx=x+s*.17*(i-3)
					put(xx,1.85,-3.29+.067*cos(i*3),.25,4.14,.36,"922546" if i%2 else "54182e","pole",-.049*s*(i-3))
					put(xx,1.28,-3.29+.067*cos(i*3),.31,.121,.4,BRASS,"pole")
				if id in [13,22,23,34]:
					disk(x,1.95,-2.94,.76,.14,GLASS if id==34 else INK)
					for j in (3 if id==22 else 1):
						P.show_piece(w,"Masque",Vector3(x+(j-1)*.38 if id==22 else x,1.93+.37*(j%2),-2.78),.52 if id==22 else 1.,-s*.24,s*.27)
				if id==24: cogs(x,2.98,-2.86,.46,12,.37,BRASS)
				if id==21:
					for j in 9: put(s*1.05,.007,-.44-.32*j,.244,.011,.036,IVORY)
		25,26,27,29,35:
			for s in [-1,1]:
				var x=s*2.86
				for n in 7:
					var h=1.8+.91*cos(n*.57+id)
					put(x+s*.184*n,h*.5,-3.46,.154,h,.171,BRASS if n%2 else IRON,"pole")
					put(x+s*.184*n,h,-3.46,.221,.067,.219,IVORY,"pole")
				if id in [27,35]: cogs(x,2.81,-3.19,.681,14,.62*s,IVORY)
				if id==29: P.show_piece(w,"Sand",Vector3(x,2.23,-3.07),1.41)
				if id==25: put(s*1.2,.004,-3.62,.085,.014,4.46,IRON)
				if id==35: A.arc(w,Vector3(s*.54,3.54,-2.12),.814,24,BRASS,.061)
