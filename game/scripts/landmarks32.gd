extends RefCounted
# Compact stage-specific scenery built into the existing static draw groups.
const M="182537"
const C="b57348"
const B="ffe1ae"
const R="ff6162"
const V="37eed1"
const P="fb90c4"
const Y="ffbf57"
const F="25483e"
const T="742340"
const W="603f34"
const HUES=["72bdff","37eed1","ff6162","ce9bff","fb90c4","ffbf57"]
var origin:Vector3
var works
var tone:String

func box(x:float,y:float,sx:float,sy:float,c:String,z:=0.,depth:=.32,a:=0.,shape:="box"):
	works.block(origin+Vector3(x,y,z),Vector3(sx,sy,depth),c,shape,Vector3(0,0,a))

func link(x:float,y:float,u:float,v:float,col:String,w:=.14,z:=.1):
	box((x+u)*.5,(y+v)*.5,Vector2(u-x,v-y).length()+.04,w,col,z,w,atan2(v-y,u-x))

func ring(x:float,y:float,r:float,c:String,n:=16,z:=.16):
	for i in n:
		var a:=TAU*i/n
		box(x+sin(a)*r,y+cos(a)*r,r*TAU/n+.065,.14,c,z,.18,-a)

func face(x:float,y:float,c:String):
	box(x,y,1.9,2.7,c,.12,.84,0.,"gem")
	for s in [-1,1]:
		box(x+s*.36,y+.15,.54,.24,M,.553,.09,s*.35)
		box(x+s*.34,y+.16,.12,.12,R,.61,.09)
	box(x,y-.59,.56,.19,M,.54,.1)

func book(x:float,y:float,w:float,h:float,col:String,a:float):
	box(x,y,w,h,col,.0,.68,a)
	for s in [-1,1]:
		box(x-sin(a)*h*.37*s,y+cos(a)*h*.37*s,w,.1,B,.37,.11,a)

func build(w,walk):
	works=w
	tone=HUES[w.region]
	var id:int=walk.stage_id
	var dir:=1 if walk.points[2].x<0 else -1
	if walk.points[2].x==0: dir=1 if id%2 else -1
	origin=Vector3(6.7*dir,0,-8.6)
	for i in 12:
		if not walk.near_path(origin,4.) and not walk.basin.gallery.contains(origin,3.) and not walk.basin.inside(origin): break
		origin.x+=dir*1.1
	box(0,-2.14,6.6,4.28,M,-.3,3.8)
	box(0,.01,6.84,.14,tone,0.,3.92)
	match id:
		1: # Broken power lines
			for i in 3:
				var x:=float(i*2-2)
				box(x,3+i*.55,.26,6.+i*1.1,W)
				for k in 3:
					box(x,4.+i+k*.72,1.72,.16,C)
					for s in [-1,1]: box(x+.65*s,4.21+i+k*.72,.19,.3,tone)
				if i<2:
					for k in 6: link(x+k*.33,5.+i+(k-2.)*(k-2.)*.08,x+(k+1)*.33,5.+i+(k-1.)*(k-1.)*.08,M,.11)
		2: # Suspended service cabin
			link(-4,6,4,7,C)
			box(0,5.51,.27,2.,M)
			box(0,3.2,4.2,3.6,T,0.,2.2)
			for k in 4: box(k-1.5,3.75,.91,1.44,tone,1.13)
			box(0,4.91,4.6,.24,B,0.,2.54)
		3:
			box(0,2.1,5.7,4.2,W,0.,2.)
			ring(-1,2.2,1.55,B,16,1.15)
			for j in 9: box(-1,1.+j*.3,2.36,.1,M,1.12)
			for j in 2: box(1.69,1.1+2*j,1.35,1.35,C,1.2,.73,0.,"gem")
			link(-1,4,2,7,tone)
		4: # Directional array
			link(-1,0,0,3,M,.37)
			for i in range(-5,6):
				var t:=i*.5
				link(t,2.7+t*t*.39,0.,5.74,C,.08)
				box(t,2.7+t*t*.39,.71,.24,B,0.,1.09,atan(t*.78))
			ring(0,5.75,.59,R,10)
		5:
			for i in 5:
				var x:=i*1.3-2.6
				link(x,0,x*.52,3.5+i%2,W,.48)
				link(x*.52,3.5+i%2,-x,6+i%3,F,.57)
				box(x,6.1+i%3,2.7,2.3,F,0.,2.,0.,"gem")
				box(x*.76,4.8+i%3,.29,.62,V)
		6:
			box(0,3,5.,5.6,"9d3043",0.,3.1,0.,"gem")
			link(0,5.1,.71,6.7,F,.43)
			box(0,2.51,3.87,1.44,M,1.41)
			for i in 9:
				box((i-4)*.37,2.58+.32*(i%2),.34,.9,B,1.68,.22,PI if i%2 else 0.,"roof")
		7:
			for i in 8:
				var a:=i*TAU/8
				link(0,3.3,3.2*sin(a),3.3+3.2*cos(a),B,.061)
			for radius in [1.,2.,3.]: ring(0,3.3,radius,tone,8)
			box(0,3.3,1.13,1.91,M,.72,1.,0.,"gem")
		8:
			for i in 7:
				var x:=i-3.
				var h:=6.-absf(x)*.73
				box(x,h*.5,.92,h,F)
				box(x,h*.5,.12,h,B,.27)
				box(x,h,.91,.2,V,.26,.27,-signf(x)*.61)
			for y in [1,3]: box(0,y,6.6,.14,C,.27)
		9:
			for j in 3:
				for i in 4-j:
					box(i*1.47+j*.73-2.2,j*1.5+.76,1.43,1.42,W,0.,1.7)
					box(i*1.47+j*.73-2.2,j*1.5+.76,1.73,.14,Y,.92,.16,.79)
			for i in 3: box((i-1)*1.12,4.8+i%2,.91,1.17,R,0.,1.,0.,"gem")
		10:
			for s in [-1,1]: box(2.6*s,3.,.52,6.,M)
			for i in 10: box((i-4.5)*.57,5.49,.55,1.82,R if i%2 else B)
			for j in 4: box(0,j*1.18+.65,4.68,.22,C)
			box(0,2.35,.27,4.69,Y)
		11:
			box(0,3,.4,6.,C)
			box(0,5.22,6.3,2.45,T,0.,5.4,0.,"roof")
			for i in 7:
				box(i-3,2.54,.103,3.9,B)
				box(i-3,1.+(i%2)*.6,.91,.32,Y)
		12:
			for j in 3:
				box(0,1.9*j+.28,6.,.32,T)
				for i in 4:
					box(1.44*i-2.15,1.9*j+1.23,1.24,1.27,[Y,P,V][(i+j)%3],0.,1.24,0.,"gem")
					box(1.44*i-2.15,1.9*j+1.23,.18,1.35,B,.63)
		13:
			box(0,3.,6.,5.9,B)
			for i in 5: box((i-2)*.76,2.8,1.,3.+sin(i),M,.23,.23,.23*(i-2),"roof")
			ring(0,3,2.81,T)
		14:
			ring(0,3.5,3.18,R)
			for i in 12:
				var a:=TAU*i/12
				link(0,3.5,3.1*sin(a),3.5+3.1*cos(a),C)
				box(3.1*sin(a),3.12+3.1*cos(a),.8,.7,Y if i%2 else P,.45)
		15:
			for i in 4:
				var x:=i*1.81-2.7
				link(x,7,x-1.,4.5,tone,.27)
				link(x-1.,4.5,x+.21,4.5,B,.23)
				link(x+.21,4.5,x-1.1,.8,tone,.31)
		16:
			for i in 8: book((i-3.5)*.78,2.8,.7,5.+cos(i),[M,T,W][i%3],.09*sin(i))
			box(0,5.81,6.9,.26,C)
		17:
			for i in 7:
				box(.32*sin(i*3.),.4+i*.82,4.92,.74,W,0.,1.3)
				box(.32*sin(i*3.),.4+i*.82,.92,.29,Y,.7)
		18:
			for i in 19: box(2.8*sin(i*4.),.48+i*.34,.25,.91,tone if i%2 else B,cos(i),.28,.16,"roof")
		19:
			for i in 7:
				link(i-3,0,(i-3)*.51,4.2,C,.18)
				link((i-3)*.51,4.2,0,6.7,B)
			ring(0,3.,1.85,tone)
		20:
			for s in [-1,1]:
				link(s*2.7,0,s*2.7,6,T,.77)
				face(s*1.26,3.7,B)
			box(0,6.,6.4,.51,C)
		21:
			for i in 6:
				link(i-2.5,0,2.5-i,5.9,W,.37)
				box(i-2.5,5.9,.8,.42,B)
			ring(0,3,1.28,P)
		22:
			for j in 3:
				for k in 3: face((k-1)*2.,1.2+j*2.06,B if (j+k)%2 else T)
		23:
			for s in [-1,1]:
				box(s*1.44,1.82,2.22,3.65,T if s==1 else M,0.,1.,0.,"roof")
				face(s*1.44,4.09,M if s==1 else B)
		24:
			for i in 10:
				var x:=i*.65-2.94
				box(x,4.,.88,2.32+absf(x)*1.8,T if i%2 else "44162f",0.,.61)
			face(0,2.4,B)
		25:
			for i in 4: box(0,1+i*1.21,6.-i,.89,"33465b",0.,1.11)
			for i in 8: box((i-3.5)*.72,2.7,.16,5.4,C,.69)
		26:
			for i in 6:
				var h:=3.+2.6*sin(i*.88)
				box(i-2.5,h*.5,.72,h,C,0.,.72,0.,"pole")
				box(i-2.5,h,.9,.13,B)
		27:
			for i in range(1,11):
				var a:=i*TAU/12
				box(2.71*sin(a),3.21+2.71*cos(a),.62,1.,Y,.0,.5,-a)
			link(0,3.2,-1.7,4.6,R,.25)
			link(0,3.2,.72,1.38,B,.32)
		28:
			for i in 6:
				box(0,3.4,5.9-i*.9,.14,tone,0.,.14,i*PI/6)
				ring(1.76*sin(i*PI/3),3.4+1.76*cos(i*PI/3),1.,C,8)
		29:
			for s in [-1,1]:
				link(-2.2*s,0,2.2*s,6,C,.35)
				box(0,3.+s*3.,5.4,.31,B)
			box(0,1.,2.36,2.,Y,.1,1.1,0.,"roof")
			box(0,3.7,.12,3.89,Y)
		30:
			for i in 5:
				for s in [-1,1]: box(s*(3.-i*.53),3.1,.27,6.1-i*.88,tone if i%2 else M)
				box(0,6.1-i*.44,6.-i*1.06,.22,B)
		31:
			for i in 12: link(0,3.4,(i-5.5)*.54,0.,W,.26)
			for i in 5: box(i-2,4.+cos(i),1.72,2.67,F,0.,1.72,.35,"gem")
			face(0,3.,B)
		32:
			box(0,3.,5.84,3.,T,0.,1.4,-.17)
			for i in 5: box(i-2.,3.31-.17*i,.79,1.43,B,.84,.29,-.17)
			for s in [-1,1]: ring(s*1.74,1.12,.88,M,10)
		33:
			book(-1.36,2.6,2.78,5.,B,.15)
			book(1.36,2.6,2.78,5.,B,-.15)
			link(0,0,0,5.3,C,.23,.46)
		34:
			for i in 3:
				book((i-1)*2,3.,1.94,5.87,T,.0)
				box((i-1)*2+.59,2.81,.22,.21,C,.57)
			face(0,4.,B)
		35:
			for s in [-1,1]: ring(s*1.46,3.5,1.66,Y)
			for i in 9: link(-2.4+i*.6,1.,2.4-i*.6,6.,C,.067)
			box(0,3.5,.53,.53,R)
	works=null
