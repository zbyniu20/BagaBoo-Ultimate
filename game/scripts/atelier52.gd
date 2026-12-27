extends RefCounted
# Build into Works' static substrate batches. No new shadow lights or colliders.
const INK="192339"
const GOLD="bb7446"
const LIT="ffe1ae"
const JADE="37eed1"
const COLORS=["72bdff","37eed1","ffbf57","ce9bff","fb90c4","ffbf57"]
const CLOTH=["33496c","316d60","ae4939","475799","8b3056","9f6239"]

static func rod(w,a:Vector3,b:Vector3,width:float,c:String):
	var d=b-a
	if d.length_squared()<.00001: return
	var rot=Basis(Quaternion(Vector3.UP,d.normalized())).get_euler()
	w.block((a+b)*.5,Vector3(width,d.length()+.01,width),c,"pole",rot)

static func arc(w,p:Vector3,r:float,count:int,c:String,gauge:float,portion:=1.,flat:=false):
	for i in count:
		var a=TAU*portion*i/count
		var b=TAU*portion*(i+1)/count
		var x=Vector3(cos(a),0,sin(a)) if flat else Vector3(cos(a),sin(a),0)
		var y=Vector3(cos(b),0,sin(b)) if flat else Vector3(cos(b),sin(b),0)
		rod(w,p+x*r,p+y*r,gauge,c)

static func lamp(w,p:Vector3,c:String):
	w.block(p,Vector3(.24,.41,.24),c,"pole")
	w.block(p+Vector3.UP*.285,Vector3(.44,.19,.44),GOLD,"roof")
	for s in [-1,1]:
		w.block(p+Vector3.UP*.21*s,Vector3(.34,.046,.34),INK,"pole")
		w.block(p+Vector3(.115*s,0,.065),Vector3(.028,.42,.028),GOLD,"pole")

static func volumes(w,p:Vector3,n:int,seed52:int):
	for j in n:
		var h=.26+.14*absf(sin(seed52+j*8.4))
		var at=p+Vector3((j-(n-1)*.5)*.136,.5*h,0)
		var tilt=.06*sin(j+seed52)
		w.block(at,Vector3(.122,h,.24),["7f4149","225865","b06b4d","495287","426859","543246"][(seed52+j*5)%6],"box",Vector3(0,0,tilt))
		w.block(at+Vector3(0,h*.22,.125),Vector3(.11,.027,.014),GOLD)

static func stacks(w,p:Vector3,k:int):
	w.block(p+Vector3.UP*1.25,Vector3(1.94,2.52,.23),INK)
	for i in 5:
		var q=p+Vector3(0,.14+i*.48,.18)
		w.block(q,Vector3(1.91,.068,.47),"813f31")
		w.block(q+Vector3.FORWARD*-.24,Vector3(1.94,.025,.02),GOLD)
		volumes(w,q+Vector3(0,.038,.058),12,k+i)
	for s in [-1,1]:
		w.block(p+Vector3(.91*s,1.3,.19),Vector3(.11,2.62,.45),"502e35")
		w.block(p+Vector3(.91*s,2.64,.19),Vector3(.19,.21,.19),GOLD,"roof")

static func tree(w,p:Vector3,sign52:int,idx:int):
	var tip=p+Vector3(sign52*.42,2.55,-.4)
	rod(w,p-Vector3.UP*.72,tip,.78,"522e36")
	for k in 6:
		var a=k*2.4+idx
		var out=Vector3(cos(a),0,sin(a))
		var branch=tip+out*(1.15+.4*sin(a))+Vector3.UP*(.88+.57*cos(k))
		rod(w,tip-Vector3.UP*1.1,branch,.235,"723e39")
		w.block(branch,Vector3(2.23,1.51,2.04),["1c4748","28635b","397966"][k%3],"gem")
		rod(w,p+Vector3.UP*.62,p+out*.91-Vector3.UP*.35,.27,"623634")
		for j in 3:
			w.block(branch+Vector3(.23*sin(k*5+j),-.68-j*.12,.34*cos(j*4+k)),Vector3(.14,.25,.13),"ffbf57" if j==0 else "ce5938","gem")
	lamp(w,tip-Vector3(sign52*.41,.64,-.4),LIT)

static func dial(w,p:Vector3,r:float,phase:float):
	arc(w,p,r,22,GOLD,.088)
	arc(w,p,r*.82,20,"784338",.043)
	for i in 12:
		var a=i*TAU/12.
		w.block(p+Vector3(sin(a),cos(a),0)*r*.9,Vector3(.048,r*.14,.06),LIT if i%3==0 else GOLD,"box",Vector3(0,0,-a))
	for a in [phase,phase*2.3]:
		rod(w,p,p+Vector3(sin(a),cos(a),.04)*r*.72,.055,LIT)
	w.block(p,Vector3.ONE*.2,GOLD,"gem")

static func portal(w,region:int,id:int,z:float):
	var c=COLORS[region]
	var p=Vector3(0,2.8,z)
	match region:
		0:
			for k in 4:
				var q=p+Vector3(0,.25*k,-.8*k)
				arc(w,q,2.3,12,"4c677a",.2,.5)
				arc(w,q,2.17,12,c,.03,.5)
		1:
			for k in 8:
				var q=p+Vector3((k-3.5)*.51,.64+sin(k*.86)*.23,0)
				rod(w,q,q-Vector3.UP*(.19+.37*absf(sin(k))),.044,"285643")
				w.block(q-Vector3.UP*(.19+.37*absf(sin(k))),Vector3(.17,.24,.14),"e49241","gem")
		2:
			for k in 15:
				var x=(k-7)*.32
				var q=p+Vector3(x,.23+.14*x*x,0)
				w.block(q,Vector3(.29,.44,.038),c if k%3==1 else CLOTH[k%6],"box",Vector3(.12,0,x*.18))
		3:
			arc(w,p,2.25,15,GOLD,.18,.5)
			arc(w,p,2.07,15,LIT,.04,.5)
			for k in 7:
				var q=p+Vector3((k-3)*.51,.62+sin(k+id)*.34,0)
				w.block(q,Vector3(.37,.45,.12),CLOTH[(k+id)%6],"box",Vector3(.4,.1,.47*sin(k)))
				w.block(q+Vector3(0,.03,.052),Vector3(.32,.33,.041),LIT,"box",Vector3(.4,.1,.47*sin(k)))
		4:
			for k in 17:
				w.block(p+Vector3((k-8)*.29,.55+.23*cos(k*.78),0),Vector3(.41,.8,.44),"852751" if k%2 else "ac3862","gem")
		5:
			dial(w,p+Vector3.UP*1.08,1.01,id*.46)
	for s in [-1,1]:
		var q=Vector3(2.34*s,0,z)
		if region==1:
			tree(w,q,s,id)
			continue
		w.block(q+Vector3.UP*1.5,Vector3(.28,3.8,.24),INK,"pole")
		for h in [.18,2.71,2.88]:
			w.block(q+Vector3.UP*h,Vector3(.44,.085,.44),GOLD,"pole")
		if region==3: stacks(w,q+Vector3(s*.7,0,-.3),id)
		if region==4:
			for k in 6:
				w.block(q+Vector3(.16*k*s,1.64,.21*sin(k*3.)),Vector3(.25,3.54,.35),"72204a" if k%2 else "a9375b","pole")
		if region==5:
			for k in 4:
				rod(w,q+Vector3.UP*(3.+k*.25),q+Vector3(s*1.31,1.2+k*.26,-.46),.14,GOLD)
		if region==0:
			for k in 4:
				w.block(q+Vector3(0,2.+k*.155,0),Vector3(.39,.075,.39),"67929e","pole")
		lamp(w,q+Vector3(-s*.21,1.96,.21),LIT)
		rod(w,q+Vector3(-s*.21,2.33,.21),q+Vector3.UP*2.7,.043,GOLD)

static func station(w):
	var face=Vector3(0,3.7,-5.43)
	w.block(face,Vector3(3.08,.087,3.08),INK,"pole",Vector3(PI/2,0,0))
	arc(w,face+Vector3.BACK*.076,1.58,44,GOLD,.095)
	arc(w,face+Vector3.BACK*.076,1.17,38,"895245",.042)
	w.block(face+Vector3.BACK*.24,Vector3.ONE*.2,LIT,"gem")
	for ring in [1.32,2.52,3.43]:
		arc(w,Vector3.UP*.022,ring,48,"986341",.029,1.,true)
	arc(w,Vector3.UP*.042,2.19,40,GOLD,.025,1.,true)

static func interior(w,p:Vector3,site:int):
	var z=p+Vector3(0,3.38,0)
	for s in [-1,1]:
		rod(w,z+Vector3(-2.44,0,s*.7),z+Vector3(2.44,0,s*.7),.12,"77403b" if site%2 else "455577")
		w.block(z+Vector3(s*1.13,-.1,.07),Vector3(.16,.095,1.73),"c68644")
	for k in 3:
		w.block(z+Vector3(k*.24-.24,-.08,-1.34),Vector3(.13,.21,.54),COLORS[site%6] if k==site%3 else INK)

static func port(w):
	for k in 5:
		var q=Vector3(-30+k*12,0,-66)
		rod(w,q,q+Vector3.UP*13.,.84,"704934")
		rod(w,q+Vector3.UP*12.,q+Vector3(8,16,0),.44,GOLD)
		rod(w,q+Vector3(8,16,0),q+Vector3(8,6,0),.06,INK)
		rod(w,q+Vector3.UP*8.,q+Vector3(4,14,0),.34,"80503b")
		w.block(q+Vector3(8,5.9,0),Vector3(2.42,1.33,1.3),CLOTH[k])
		for j in 6: w.block(q+Vector3(7.+j*.4,5.9,.68),Vector3(.061,1.31,.1),INK)
		w.block(q+Vector3(0,13,0),Vector3.ONE*.28,"ff6162","gem")
