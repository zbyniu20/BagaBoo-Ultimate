extends RefCounted
# Build the six coachworks from cross sections. Cache by edition, not by player.
const TINT=["ff4928","34c691","7590ff","ffb343","ce568e","eae0cb","63c5ec","a695f0","ffe248","ef6c43","00b89d","526990","803fc7","1fbeac","eddfcb","ee6235","5674ed","c4dbdf"]
const WIDTH=[.83,.86,.814,.84,.78,.85]
const LENGTH=[1.74,1.66,1.72,1.78,1.58,1.75]
const TOP=[1.14,1.62,1.34,1.49,1.05,1.78]
const BASE=[.68,.96,.78,.92,.65,.92]
const DARK="101527"
const TYRE="12121c"
const STEEL="a7bcd6"
const GLASS="28476d"
const TRIM="323857"
static var cache={}
var builder
var ink
var car
var color
var type
var tier
var width
var length
var waist
var top
var accent
static func build(parent,library,model,custom):
	var body=Node3D.new()
	parent.add_child(body)
	var id=model-12
	var coat=TINT[id] if custom=="" else custom
	var key="fleet81-%02d-"%id+coat
	if cache.has(key):
		for pair in cache[key]:
			var node=MeshInstance3D.new()
			body.add_child(node)
			node.mesh=pair[0]
			node.material_override=pair[1]
			node.cast_shadow=0
		return body
	var maker=new()
	maker.make(body,library,id,coat,key)
	cache[key]=[]
	for child in body.get_children():
		child.cast_shadow=0
		cache[key].append([child.mesh,child.material_override])
	return body
func trim(p,s,t,kind="box",rot=Vector3.ZERO):
	var n=ink.shape(car,p,s,t,kind)
	n.rotation=rot
func facet(a,b,c,shade):
	var normal=(b-a).cross(c-a).normalized()
	if normal.length_squared()<.2: return
	for p in [a,b,c]:
		builder.set_color(Color(shade))
		builder.set_normal(normal)
		builder.add_vertex(p)
func quad(a,b,c,d,shade):
	facet(a,b,c,shade)
	facet(c,d,a,shade)
func shell(sections,shade):
	var prev=[]
	for row in sections:
		var z=row[0]*length
		var w=row[1]*width
		var y=row[2]
		var floor_y=row[3]
		var cap=w*row[4]
		var bevel=minf(.115,(y-floor_y)*.4)
		var ring=[Vector3(-w*.86,floor_y,z),Vector3(-w,floor_y+bevel,z),Vector3(-w,y-bevel,z),Vector3(-cap,y,z),Vector3(cap,y,z),Vector3(w,y-bevel,z),Vector3(w,floor_y+bevel,z),Vector3(.86*w,floor_y,z)]
		if prev:
			for i in 8:
				var j=(i+1)%8
				quad(prev[i],ring[i],ring[j],prev[j],shade)
		else:
			for i in range(1,7): facet(ring[0],ring[i],ring[i+1],shade)
		prev=ring
	for i in range(1,7): facet(prev[0],prev[i+1],prev[i],shade)
func make(node,library,id,coat,key):
	car=node
	ink=library
	type=id%6
	tier=id/6
	color=coat
	width=WIDTH[type]
	length=LENGTH[type]-.035*tier
	waist=BASE[type]+.012*tier
	top=TOP[type]+.055*tier
	accent=["ebf0ec","ffb744","6cf5ed"][tier]
	builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nose=waist-[.17,.04,.12,.06,.13,.06][type]
	var tail=waist+[.05,.05,.03,0.,.03,.04][type]
	var floor_y=.23 if type in [1,3] else .15
	shell([[-1,.83,nose,floor_y+.04,.86],[-.86,1.,nose+.075,floor_y,.84],[-.58,.99,waist+.05,floor_y,.92],[-.19,.94,waist,floor_y,.88],[.23,.94,waist,floor_y,.91],[.63,1.,tail+.05,floor_y,.88],[.92,.98,tail,floor_y,.92],[1.,.88,tail-.04,floor_y+.06,.84]],color)
	var start=[-.54,-.58,-.52,-.53,-.42,-.8][type]
	var rear=[.7,.91,.93,.12,.28,.96][type]
	var roof_a=start+[.39,.19,.3,.2,.26,.18][type]
	var roof_b=rear-[.41,.08,.28,.06,.12,.05][type]
	if type!=4 or tier==2:
		shell([[start,.83,waist+.09,waist-.075,.95],[roof_a,.8,top,waist-.06,.82],[roof_b,.81,top-.013,waist-.06,.83],[rear,.84,waist+.135,waist-.052,.94]],GLASS)
		trim(Vector3(0,top,(roof_a+roof_b)*length*.5),Vector3(width*1.41,.078,(roof_b-roof_a)*length+.08),DARK if tier==1 else color)
		for side in [-1,1]:
			for pair in [[start,roof_a],[rear,roof_b]]:
				var from=Vector3(width*side*.84,waist,pair[0]*length)
				var to=Vector3(width*side*.69,top,pair[1]*length)
				var post=ink.shape(car,(from+to)/2.,Vector3(.074,from.distance_to(to),.082),color)
				post.basis=Basis(Quaternion(Vector3.UP,(to-from).normalized()))*Basis.from_scale(post.scale)
			if type in [1,2,5]:
				trim(Vector3(width*.814*side,(top+waist)/2.,.09),Vector3(.078,top-waist,.079),DARK)
	else:
		trim(Vector3(0,waist+.21,-.51),Vector3(1.31,.43,.045),GLASS,"box",Vector3(.54,0,0))
		for side in [-1,1]:
			trim(Vector3(side*.35,waist+.15,.14),Vector3(.44,.49,.21),DARK,"gem")
			trim(Vector3(side*.35,waist+.36,.18),Vector3(.3,.16,.17),accent,"gem")
	wheels()
	details()
	ink.combine(car,key)
	var shell_node=MeshInstance3D.new()
	car.add_child(shell_node)
	builder.index()
	shell_node.mesh=builder.commit()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.38
	mat.metallic=.23
	shell_node.material_override=mat
func wheels():
	var r=[.312,.391,.339,.366,.305,.352][type]
	for side in [-1,1]:
		for end in [-1,1]:
			var p=Vector3(side*width*.962,r,end*length*.648)
			for k in 4:
				var radius=r*[2.,1.51,1.32,.56][k]
				trim(p+Vector3.RIGHT*side*[0.,.12,.136,.154][k],Vector3(radius,[.267,.034,.036,.046][k],radius),[TYRE,STEEL,TRIM,accent][k],"pole",Vector3(0,0,PI/2))
			for j in 3+tier:
				trim(p+Vector3.RIGHT*side*.16,Vector3(.022,r*1.32,.041),STEEL,"box",Vector3(j*PI/(3+tier),0,0))
			for j in range(-2,3):
				var t=j*.54
				trim(p+Vector3(.047*side,cos(t)*(r+.047),sin(t)*(r+.047)),Vector3(.164,.072,r*.65),DARK if type in [1,3] else color,"box",Vector3(t,0,0))
func details():
	var grille_y=[.33,.565,.45,.524,.355,.46][type]
	var grille_h=[.16,.413,.18,.365,.148,.31][type]
	var grille_w=[.88,.838,1.12,1.12,.688,1.12][type]
	trim(Vector3(0,grille_y,-length-.019),Vector3(grille_w,grille_h,.082),DARK)
	if type in [1,3]:
		trim(Vector3(0,.27,-length-.068),Vector3(1.55,.154,.176),TRIM)
		for s in [-1,1]:
			trim(Vector3(s*.36,.49,-length-.163),Vector3(.074,.534,.068),STEEL)
			trim(Vector3(s*.59,.29,-length-.162),Vector3(.118,.118,.043),"ffdf90")
		trim(Vector3(0,.742,-length-.164),Vector3(.77,.081,.069),STEEL)
	elif type in [2,5]:
		trim(Vector3(0,waist-.131,-length-.023),Vector3(1.25,.126,.112),DARK)
		trim(Vector3(0,waist-.1,-length-.083),Vector3(1.15,.019,.016),"72bdff")
	elif type==0:
		trim(Vector3(0,.274,-length-.047),Vector3(1.44,.05,.22),DARK)
		for s in [-1,1]:
			trim(Vector3(s*.522,.312,-length-.051),Vector3(.249,.126,.072),TRIM)
			trim(Vector3(s*.532,.335,-length-.112),Vector3(.265,.041,.045),accent)
	else:
		trim(Vector3(0,.33,-length-.08),Vector3(1.34,.075,.09),STEEL)
	trim(Vector3(0,.214,-length),Vector3(width*1.77,.06,.18),TRIM)
	trim(Vector3(0,.395,length),Vector3(width*1.66,.25,.058),DARK)
	trim(Vector3(0,.415,length+.04),Vector3(.421,.123,.032),accent)
	for i in 5:
		if type==1:
			trim(Vector3((i-2)*.14,grille_y,-length-.07),Vector3(.043,grille_h*.86,.024),STEEL)
		else:
			trim(Vector3(0,grille_y+grille_h*.153*(i-2),-length-.068),Vector3(grille_w*.93,.013,.024),TRIM if tier==0 else STEEL)
	trim(Vector3(0,grille_y,-length-.089),Vector3(.111,.111,.032),accent,"box",Vector3(0,0,.785))
	for s in [-1,1]:
		trim(Vector3(width*s,.292,0),Vector3(.058,.096,length*.84),TRIM)
		trim(Vector3(width*.957*s,waist-.156,0),Vector3(.044,.045,1.43),accent)
		trim(Vector3(width*.99*s,waist-.079,.094),Vector3(.044,.049,.18),STEEL)
		trim(Vector3(width*.941*s,waist+.13,-.54),Vector3(.24,.114,.166),DARK,"gem")
		var lens_y=[.492,.655,.671,.71,.575,.79][type]
		if type in [1,4]:
			var r=.243 if type==1 else .199
			trim(Vector3(.536*s,lens_y,-length),Vector3(r+.075,.174,r+.075),DARK,"pole",Vector3(PI/2.,0,0))
			trim(Vector3(.536*s,lens_y,-length-.095),Vector3(r,.046,r),"fff6ac","pole",Vector3(PI/2.,0,0))
		else:
			var slope=s*[.26,0.,-.095,0.,0.,.04][type]
			trim(Vector3(.514*s,lens_y,-length-.036),Vector3(.403,.142,.106),TRIM,"box",Vector3(0,0,slope))
			trim(Vector3(.514*s,lens_y+.01,-length-.096),Vector3(.324,.06,.034),"fff6ac","box",Vector3(0,0,slope))
			trim(Vector3(.673*s,lens_y,-length-.102),Vector3(.03,.07,.032),"ffbd61")
		trim(Vector3(s*.44,.205,-.045),Vector3(.011,.082,.518),DARK)
		if type in [1,2,3,5]:
			trim(Vector3(s*width*.96,waist-.306,.037),Vector3(.03,.37,.018),DARK)
		if type==0:
			trim(Vector3(.43*s,waist+.049,-.934),Vector3(.21,.036,.32),DARK,"box",Vector3(-.14,0,0))
		trim(Vector3(.5*s,waist-.14,length+.023),Vector3(.4,.1,.049),"ff4939")
		trim(Vector3(.48*s,.242,length),Vector3(.13,.21,.13),STEEL,"pole",Vector3(PI/2,0,0))
		if tier==1:
			trim(Vector3(.15*s,waist+.035,-length*.685),Vector3(.098,.02,length*.37),accent,"box",Vector3(.18,0,0))
	match type:
		0,4:
			for s in [-1,1]: trim(Vector3(s*.47,waist+.15,length*.89),Vector3(.062,.31,.14),DARK)
			trim(Vector3(0,waist+.31,length*.89),Vector3(1.74,.06,.29),accent if tier==2 else TRIM)
		1:
			for s in [-1,1]: trim(Vector3(s*.45,top+.08,.28),Vector3(.056,.123,1.85),STEEL)
			for k in 4: trim(Vector3((k-1.5)*.24,top+.17,-.59),Vector3(.194,.134,.15),"ffcf61")
			trim(Vector3(0,waist+.064,length),Vector3(.65,.234,.65),TYRE,"pole",Vector3(PI/2,0,0))
		2:
			trim(Vector3(0,waist+.18,length*.86),Vector3(1.37,.078,.2),DARK)
			for i in 6: trim(Vector3(0,waist+.07+i*.036,.92-i*.083),Vector3(1.21,.042,.087),TRIM)
		3:
			trim(Vector3(0,waist+.04,.96),Vector3(1.26,.14,1.41),DARK)
			for s in [-1,1]: trim(Vector3(s*.69,waist+.13,.96),Vector3(.132,.298,1.52),color)
			for i in tier+1: trim(Vector3((i-1)*.34,waist+.286,1.02),Vector3(.32,.33,.52),accent)
		5:
			for s in [-1,1]:
				trim(Vector3(.72*s,(waist+top)/2.,.917),Vector3(.11,top-waist,.98),color)
				trim(Vector3(.78*s,top-.31,.916),Vector3(.034,.12,.61),accent)
			trim(Vector3(0,top+.095,.51),Vector3(.98,.17,1.08),STEEL)
	if tier==2 and type not in [0,4]:
		for s in [-1,1]: trim(Vector3(.25*s,top+.103,-.24),Vector3(.47,.115,.189),"65ddff" if s==1 else "ffa948")
