extends RefCounted
# Build all scenery into the venue's existing MultiMesh batches.
const BASE=["242948","213743","393249","402340","482936","282443","26344b","39304a","242b3d","1f3a40","382a45","362f47"]
const GOLD="ffbd61"
const DARK="18243a"
const SILVER="98b3ca"
const IVORY="fff1ca"
const COAL="32273a"
const OAK="935643"
const BOX=0
const CONE=1
const ROUND=2
const BALL=3
const LIGHT=4
static func build(w,i,col):
	w.part(Vector3.DOWN*.34,Vector3(44,.68,44),BASE[i])
	# Each pattern leaves a playable central hub and the starting aisle open.
	for j in 24:
		var r=j*PI/12.
		var v=Vector3(sin(r),0,cos(r))
		var p=v*(8. if j%2==0 else 15.)
		var side=1 if j%2 else -1
		var grid=Vector3((j%6-2.5)*5,0,(j/6-1.5)*6.)
		match i:
			0: p=v*(7. if j%3==0 else 15.)
			1: p=grid
			2: p=Vector3(side*(4+j%4),0,j/2*2.85-15)
			3: p=v*(6.+j%4*3.1)
			4: p=Vector3(j/2*2.8-15,0,side*(4+absf(sin(j*.4))*6))
			5: p=v*(4.8+.51*j)
			6: p=Vector3(side*(7+j%3*3),0,j/2*2.9-16)
			7: p=Vector3(side*6,0,j/2*5.-12).rotated(Vector3.UP,PI/2 if j>=12 else 0.)
			8: p=grid.rotated(Vector3.UP,.52)
			9: p=v*(10.3+4.*sin(4*r))
			10: p=Vector3(grid.x,0,(j/6)*3.6-10+absf(grid.x)*.18)
			11: p=v*(7.5 if j%3 else 14.5)
		if p.length()<3. or maxf(absf(p.x),absf(p.z))>17.1 or absf(p.x)<1.9: continue
		var keep=true
		for other in w.obstacles:
			if p.distance_squared_to(other)<9.: keep=false
		for spot in [Vector3(-7.5,0,-3),Vector3(-2.5,0,-7),Vector3(2.5,0,-3),Vector3(7.5,0,-7)]:
			if p.distance_squared_to(spot)<3.5: keep=false
		if keep: w.obstacles.append(p)
	for k in 4:
		var r=k*PI/2
		var b=Basis(Vector3.UP,r)
		w.part(b*Vector3(0,1.1,21),Vector3(43,2.2,1.22),DARK,BOX,r)
		for y in [.16,1.88]: w.part(b*Vector3(0,y,20.36),Vector3(42,.055,.046),col,LIGHT,r)
		for j in range(-4,5):
			var q=b*Vector3(j*4.85,0,21.1)
			var height=4.+2.*cos(j*1.67)
			if i in [1,9]:
				w.part(q+Vector3.UP*2.,Vector3(.61,5.,.66),OAK,ROUND)
				for m in 3:
					w.part(q+Vector3(m-1,height+2.-.7*abs(m-1),0),Vector3(4.,4.,4.),["268377","865590","e28b73"][m],BALL)
				w.part(b*Vector3(j*4.85,3.8,20.),Vector3(.48,.62,.48),GOLD,LIGHT,r)
			elif i in [2,6]:
				w.part(q+Vector3.UP*height*.55,Vector3(4.66,height,2.1),[OAK,"397193",COAL][(j+4)%3],BOX,r)
				for dx in [-1.8,-1.,0.,1.,1.8]:
					w.part(q+Vector3.UP*height*.56+b*Vector3(dx,0,-1.1),Vector3(.086,height,.15),SILVER,BOX,r)
			elif i in [3,11]:
				w.part(q+Vector3.UP*2.6,Vector3(4.8,5.2,1.8),[COAL,"6f3552"][abs(j)%2],BOX,r)
				w.part(q+Vector3.UP*6.92,Vector3(6.,4.1,4.),col if j%2==0 else "ba4057",CONE)
				for y in [2.4,4.78]: w.part(q+Vector3.UP*y,Vector3(4.85,.13,2.16),GOLD,LIGHT,r)
				w.part(q+Vector3.UP*9.1,Vector3(.43,.43,.43),GOLD,BALL)
			elif i==4:
				w.part(q+Vector3.UP*height,Vector3(2.64,height*2.,2.64),COAL,ROUND)
				for h in [height,height*2.]: w.part(q+Vector3.UP*h,Vector3(2.84,.39,2.84),"f66942",LIGHT)
				for dx in [-1.7,1.7]:
					w.part(q+b*Vector3(dx,3.,0),Vector3(.34,6.1,.34),SILVER,ROUND)
			elif i in [7,8,10]:
				w.part(q+Vector3.UP*4.,Vector3(1.,8.,1.),"585171",ROUND,r)
				w.part(q+Vector3.UP*7.7,Vector3(4.89,.8,1.31),SILVER,BOX,r)
				for dx in [-1,1]:
					w.part(q+b*Vector3(dx*1.27,6.48,0),Vector3(.38,3.5,.4),col,LIGHT,r,.79*dx)
				if k%2==1 and i!=10: w.part(q+Vector3.UP*9.,Vector3(2.56,2.5,2.56),BASE[i],CONE)
			elif j%2==0: w.spire(q,col,height+1.)
		# Paint the play surface with the same instance batches as the walls.
		if i in [0,5,7,11]:
			var radius=[10.4,6.1,13.,8.5][[0,5,7,11].find(i)]
			for j in 15:
				var yaw=r+j*PI/30.
				var line=Basis(Vector3.UP,yaw)
				w.part(line*Vector3(0,.012,radius),Vector3(radius*.099,.018,.13),Color(col).darkened(.48),LIGHT,yaw)
				w.part(line*Vector3(0,.012,radius+.64),Vector3(.081,.019,.78 if j%5==0 else .19),GOLD if j%5==0 else col,LIGHT,yaw)
		if k<2 and i in [1,8,9,11]:
			for j in range(-4,5):
				w.part(b*Vector3(j*4.,.009+.004*k,0),Vector3(.07,.014,40),Color(col).darkened(.57),BOX,r)
		if k%2==0 and i in [2,3,4,6,10]:
			var shade=["986646","913750","733d32","435276","842943"][[2,3,4,6,10].find(i)]
			w.part(b*Vector3(3.12,.006,0),Vector3(.82,.011,40),shade,BOX,r)
			for j in range(-9,10):
				w.part(b*Vector3(3.12,.021,j*2.),Vector3(.8,.019,.23),IVORY if i==6 else GOLD,LIGHT,r+(.54 if i in [2,4] else 0.))
			if i==10:
				w.part(b*Vector3(1.34,.006,0),Vector3(2.68,.012,40),"6e2441",BOX,r)
				for j in 12:
					w.part(b*Vector3(2.47,.018,j*3.-17),Vector3(.19,.012,.19),GOLD,LIGHT,r+PI/4)
		if i==3:
			for j in range(-12,13):
				var high=6.+3.*pow(j/12.,2.)
				w.part(b*Vector3(j*1.6,high,18.86),Vector3(1.68,.083,.086),COAL,BOX,r,-.026*j)
				w.part(b*Vector3(j*1.6,high-.19,18.86),Vector3(.31,.36,.32),[GOLD,"ff657c","70dbc0"][j%3],LIGHT,r)
	for k in 2:
		var z=1 if k==0 else -1
		var p=Vector3(0,.026,z*7.)
		w.part(p,Vector3(3.2,.049,3.2),DARK,ROUND)
		for j in 12:
			var r=j*TAU/12
			w.part(p+Vector3(sin(r)*1.28,.03,cos(r)*1.28),Vector3(.58,.035,.16),"5fffd9" if not k else GOLD,LIGHT,r)
		for side in [-1,1]:
			if k:
				w.part(p+Vector3(.24*side,.027,0),Vector3(.16,.047,.89),GOLD,LIGHT)
			else:
				for step in [-.27,.27]:
					w.part(p+Vector3(.25*side,.027,step),Vector3(.67,.047,.15),"5fffd9",LIGHT,-side*.61)
	landmark(w,i,col)
static func hoop(w,p,radius,col,tilt=0.,yaw=0.):
	var b=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,tilt)
	for n in 40:
		var r=n*TAU/40
		var u=b*Vector3(sin(r),cos(r),0.)
		var basis=b*Basis(Vector3.FORWARD,r)
		if not w.layers.has(4): w.layers[4]=[]
		w.layers[4].append([Transform3D(basis*Basis.from_scale(Vector3(radius*.16,.13,.14)),p+u*radius),Color(col)])
static func landmark(w,i,col):
	var p=Vector3(0,8,-22)
	match i:
		0:
			# Giant telescope supported by the back wall.
			var axis=Vector3(.8,.6,0)
			for j in 4:
				w.part(p+axis*(j*2.7-4),Vector3(2.+.72*j,3.8,2.+.72*j),[DARK,"5978a6",DARK,"276b91"][j],ROUND,0,.927)
				w.part(p+axis*(j*2.7-2.7),Vector3(2.2+.72*j,.19,2.2+.72*j),GOLD,ROUND,0,.927)
			for k in range(-4,5): w.part(p+Vector3(k*1.72,-5.,.3),Vector3(.17,6.8,.31),col,BOX,0,k*.16)
			for x in [-12,12]:
				hoop(w,p+Vector3(x,0,0),3.7,col)
				hoop(w,p+Vector3(x,0,0),2.73,GOLD,.69)
		5:
			p=Vector3(0,9.,0)
			for k in 3: hoop(w,p,6.2+k*2.,[GOLD,col,IVORY][k],PI/2.+.27*(k-1),k*1.92)
			w.part(p,Vector3.ONE*4.8,GOLD,BALL)
			for j in 18:
				var r=j*TAU/18
				w.part(p+Vector3(sin(r)*8,cos(r*2.)*1.06,cos(r)*8),Vector3.ONE*(.53+j%3*.38),col if j%2 else "ac64c2",BALL)
			hoop(w,Vector3(0,6,-21),4.3,GOLD)
		1,9:
			if i==9:
				for z in [-18,-9,0,9,18]:
					for side in [-1,1]:
						w.part(Vector3(side*10,12.,z),Vector3(22.36,.41,.41),col,BOX,0,.465*side)
						w.part(Vector3(side*19.86,5.,z),Vector3(.41,10.,.41),SILVER)
				for n in 19:
					var f=n*2.-18.
					w.part(Vector3(f,9.-absf(f)*.28,-21),Vector3(1.31,9.-absf(f)*.55,.27),col,BOX)
			for x in [-16,0,16]:
				for j in 15:
					var z=j*2.8-19.6
					var y=7.+cos(j*.92)
					w.part(Vector3(x,y,z),Vector3(.35,.52,.35),GOLD,LIGHT)
					w.part(Vector3(x,y+.4,z),Vector3(.57,.24,.57),COAL,CONE)
			if i==9:
				for x in range(-20,21,5):
					for side in [-1,1]:
						w.part(Vector3(x,9,side*10),Vector3(.24,.24,21),SILVER,BOX)
		2:
			for side in [-1,1]:
				w.part(Vector3(0,6,side*20.8),Vector3(.55,17,.6),OAK,ROUND)
				for j in 3:
					w.part(Vector3(0,6+j*3,side*20.4),Vector3(15.-j*3.,.24,.34),GOLD,BOX)
					for x in range(-3,4):
						w.part(Vector3(x*(1.9-.4*j),7.4+j*3,side*20.5-.65*cos(x*.5)),Vector3(1.95-.4*j,2.54,.22),IVORY if j%2==0 else "973a43",BOX,.21*sin(x*.5))
		3:
			p.y=10.
			for r in [6.,7.]: hoop(w,p,r,col if r==6 else GOLD)
			for k in 12:
				var r=k*TAU/12
				w.part(p+Vector3(sin(r)*3.5,cos(r)*3.5,0),Vector3(.13,7,.14),SILVER,BOX,0,r)
				w.part(p+Vector3(sin(r)*7,cos(r)*7,.37),Vector3(1.51,1.37,1.34),["ff5365","65debe","ffca55"][k%3])
		4:
			for z in [-14,0,14]:
				w.part(Vector3(0,8,z),Vector3(1.31,44,1.31),COAL,ROUND,0,PI/2)
				for x in range(-18,20,3): w.part(Vector3(x,8,z),Vector3(.18,1.56,1.56),GOLD,LIGHT)
			for side in [-1,1]:
				for n in 9: w.part(Vector3(side*10,.019,(n-4)*4),Vector3(.12,.03,3.6),"ff6834",LIGHT)
		6:
			for n in range(-4,5):
				w.part(Vector3(0,.026,n*4.),Vector3(.18,.032,2.2),IVORY,LIGHT)
				for s in [-1,1]:
					w.part(Vector3(s*5.,.03,n*4.),Vector3(.62,.052,.25),GOLD,LIGHT)
			w.part(p,Vector3(5,16,5),DARK,ROUND)
			w.part(p+Vector3.UP*6,Vector3(8.7,2.5,8.7),col,ROUND)
			w.part(p+Vector3.UP*8,Vector3(9,1,9),SILVER,ROUND)
		11:
			for n in 5:
				var y=4.+n*2.66
				var breadth=16.-n*2.
				w.part(Vector3(0,y,-23),Vector3(breadth,2.71,5.),COAL)
				w.part(Vector3(0,y+1.24,-23),Vector3(breadth+2.55,.29,6.),GOLD,LIGHT)
				w.part(Vector3(0,y+1.53,-23),Vector3(breadth+2.55,.44,6.),DARK)
				for k in range(-2,3):
					w.part(Vector3(k*breadth*.16,y,-20.4),Vector3(.37,1.45,.1),col,LIGHT)
			hoop(w,p+Vector3(0,12,0),2.47,GOLD)
		7:
			w.part(p,Vector3(6,15,4),BASE[i])
			w.part(p+Vector3.UP*11,Vector3(9,9,8),col,CONE)
			hoop(w,p+Vector3(0,2,2.2),2.52,GOLD)
			for j in 12:
				var r=j*TAU/12
				w.part(p+Vector3(2.13*sin(r),2+2.13*cos(r),2.24),Vector3(.16,.46,.12),IVORY,LIGHT,0,r)
			w.part(p+Vector3(.47,2.64,2.41),Vector3(.19,1.64,.15),col,LIGHT,0,.64)
			w.part(p+Vector3(-.44,2.12,2.43),Vector3(.99,.16,.17),col,LIGHT)
		8:
			for s in [-1,1]:
				for x in range(-16,17,4): w.part(Vector3(x,8,s*3),Vector3(.57,.71,29),SILVER,BOX,0,s*.14)
			hoop(w,p+Vector3(0,-2.,2),3.7,"a2efcb")
		10:
			w.part(p,Vector3(19,10.,.57),DARK)
			w.part(p+Vector3.BACK*.33,Vector3(18,9.,.13),"6a5490",LIGHT)
			w.part(p+Vector3(.1,0.,.61),Vector3(4.,4.,.68),GOLD,BALL)
			for j in range(-8,9):
				var h=2.+1.8*cos(7.6*j)
				w.part(p+Vector3(j,-4.5+h/2.,1.),Vector3(1.,h,.28),DARK)
				for d in range(int(h*2.)): w.part(p+Vector3(j,-4.31+d*.49,1.23),Vector3(.43,.13,.07),IVORY,LIGHT)
			for s in [-1,1]: w.part(p+Vector3(s*9.7,0,1.),Vector3(2.4,12.,1.47),"9e2544")
static func cover(w,p,i,col,j):
	match i:
		0,5:
			w.part(p+Vector3.UP*.65,Vector3(1.64,1.34,1.64),DARK,ROUND)
			w.part(p+Vector3.UP*1.32,Vector3(1.85,.12,1.85),GOLD,LIGHT)
			w.part(p+Vector3.UP*2.11,Vector3.ONE*1.43,col,BALL)
			hoop(w,p+Vector3.UP*2.11,1.03,GOLD,.63,j*.51)
		1,9:
			w.part(p+Vector3.UP*1.45,Vector3(.61,3.,.6),OAK,ROUND)
			for k in 4:
				var offset=Vector3(.63*sin(k*1.57),2.55+k*.24,.6*cos(k*1.57))
				w.part(p+offset,Vector3.ONE*1.91,[col,"327f6a","965997","ba6772"][(k+j)%4],BALL)
			w.part(p+Vector3(0,1.75,-.53),Vector3(.41,.5,.4),GOLD,LIGHT)
		2,6:
			for k in range(1+j%2):
				var q=p+Vector3.UP*(.79+k*1.57)
				w.part(q,Vector3(1.62,1.51,1.61),OAK if i==2 else "446379")
				for s in [-1,1]:
					w.part(q+Vector3(0,s*.66,0),Vector3(1.72,.094,1.71),GOLD if i==2 else IVORY)
					w.part(q+Vector3(0,0,s*.82),Vector3(.12,1.92,.08),DARK,BOX,0,.75)
		3,11:
			w.part(p+Vector3.UP*1.14,Vector3(1.44,2.24,1.44),COAL,ROUND)
			for k in 6:
				var t=k*PI/3
				w.part(p+Vector3(.66*sin(t),1.2,.66*cos(t)),Vector3(.23,2.26,.24),col,BOX,t)
			w.part(p+Vector3.UP*2.88,Vector3(2.,1.36,2.),GOLD,CONE)
		4:
			w.part(p+Vector3.UP*1.48,Vector3(1.81,3.,1.81),COAL,ROUND)
			for y in [.25,.43,1.49,2.66]: w.part(p+Vector3.UP*y,Vector3(1.92,.12,1.92),"ff8439",LIGHT)
			w.part(p+Vector3.UP*3.45,Vector3(1.66,1.32,1.66),GOLD,CONE)
		7,8:
			w.part(p+Vector3.UP*1.42,Vector3(1.67,2.85,1.68),"625378" if i==7 else "445264",ROUND)
			for y in [.21,2.7]: w.part(p+Vector3.UP*y,Vector3(1.89,.36,1.89),DARK,ROUND)
			w.part(p+Vector3.UP*1.51,Vector3(.11,.97,1.77),col,LIGHT)
		10:
			w.part(p+Vector3.UP*.85,Vector3(1.97,1.76,1.66),"802441")
			w.part(p+Vector3.UP*1.9,Vector3(2.,.41,1.68),DARK)
			for side in [-1,1]: w.part(p+Vector3(.48*side,1.,-.85),Vector3(.61,.61,.09),GOLD,BALL)
