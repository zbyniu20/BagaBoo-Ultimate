extends RefCounted
const Lang=preload("res://scripts/locale_book.gd")
const Hats=preload("res://scripts/wardrobe.gd")
const SIZE:=[201,17,6,6,6,6,8,8]
const LIMIT:=201*17*6*6*6*6*8*8
const COLORS:=["","a34a2b","9b1838","b17b18","288151","0c8785","2365ab","563092","ac467d","363544","b1a99c","643827","667d20","8c98c5","e2663d","35acb5","7754b3"]
const METAL:=["","f9ba56","46e9cf","e05555","72bfff","d696ff"]
const ITEMS:=[[],["Auto","Copper","Ruby","Solar","Pine","Lagoon","Cobalt","Iris","Cherry","Carbon","Polar","Mocha","Kiwi","Glacier","Magma","Plasma","Nebula"],
	["","Aviator","Sonar","Racer","Frost","Eclipse"],["","Tempo","Radar","Pulse","Diver","Nova"],
	["","Anchor","Delta","Ember","Arctic","Orbit"],["","Star","Beacon","Cross","Ice","Gem"],[],
	["Radio C","","","Solo","FM","Aqua","Gold","Violet"]]
const WORDS:=[
	"Headwear|Nakrycia głowy|Kopfbedeckung|Sombreros|Chapeaux|Hoofddeksels|Copricapi|Chapéus",
	"Fur|Futro|Fell|Pelaje|Fourrure|Vacht|Pelliccia|Pelo",
	"Glasses|Okulary|Brillen|Gafas|Lunettes|Brillen|Occhiali|Óculos",
	"Watches|Zegarki|Uhren|Relojes|Montres|Horloges|Orologi|Relógios",
	"Neckwear|Ozdoby szyi|Halsschmuck|Collares|Colliers|Kettingen|Collane|Colares",
	"Pins|Przypinki|Anstecker|Insignias|Broches|Speldjes|Spille|Emblemas",
	"Gloves|Rękawice|Handschuhe|Guantes|Gants|Handschoenen|Guanti|Luvas",
	"Radio kit|Zestaw radiowy|Funkset|Equipo de radio|Kit radio|Radioset|Kit radio|Kit de rádio",
	"Style shop|Sklep ze strojami|Stilshop|Tienda de ropa|Boutique|Kledingwinkel|Negozio|Loja de estilo",
	"Remove|Zdejmij|Ablegen|Quitar|Retirer|Afdoen|Togli|Retirar",
	"Wear|Załóż|Anlegen|Equipar|Équiper|Dragen|Indossa|Usar",
	"Equipped|Założone|Angelegt|Equipado|Équipé|Aan|Indossato|Em uso",
	"Buy and wear|Kup i załóż|Kaufen und tragen|Comprar y equipar|Acheter et porter|Koop en draag|Compra e indossa|Comprar e usar",
	"Cancel|Anuluj|Abbrechen|Cancelar|Annuler|Annuleren|Annulla|Cancelar",
	"Earn 1 ◆ per 2 XP|Zdobywaj 1 ◆ za 2 XP|1 ◆ je 2 EP|1 ◆ por 2 XP|1 ◆ pour 2 XP|1 ◆ per 2 XP|1 ◆ ogni 2 XP|1 ◆ por 2 XP",
	"Confirm purchase|Potwierdź zakup|Kauf bestätigen|Confirmar compra|Confirmer l’achat|Bevestig aankoop|Conferma acquisto|Confirmar compra",
	"Saved|Zapisano|Gespeichert|Guardado|Enregistré|Opgeslagen|Salvato|Guardado",
	"No gear|Bez dodatków|Ohne Zubehör|Sin accesorios|Sans accessoires|Zonder extra’s|Senza accessori|Sem acessórios",
	"No radio|Bez radia i słuchawki|Ohne Funk|Sin radio|Sans radio|Zonder radio|Senza radio|Sem rádio",
	"Back|Wróć|Zurück|Volver|Retour|Terug|Indietro|Voltar",
	"Mirror|Lustro|Spiegel|Espejo|Miroir|Spiegel|Specchio|Espelho",
	"Outfits|Moje zestawy|Outfits|Conjuntos|Tenues|Outfits|Completi|Conjuntos",
	"Save|Zapisz|Speichern|Guardar|Enregistrer|Opslaan|Salva|Guardar",
	"Empty|Puste|Leer|Vacío|Vide|Leeg|Vuoto|Vazio",
	"Replace|Zastąp|Ersetzen|Sustituir|Remplacer|Vervangen|Sostituisci|Substituir",
	"Missing|Brakuje|Fehlen|Faltan|Manque|Tekort|Mancano|Faltam"]
static func t(i:int)->String: return WORDS[i].split("|")[Lang.index]

# IDs 0..200 retain the original hat-only meaning. No wallet data goes on the wire.
static func pack(values:Array)->int:
	if values.size()!=SIZE.size(): return 0
	var n:=0
	for i in range(7,-1,-1):
		if typeof(values[i])!=TYPE_INT or values[i]<0 or values[i]>=SIZE[i]: return 0
		n=n*SIZE[i]+values[i]
	return n

static func unpack(code:int)->Array:
	var out:=[]
	if code<0 or code>=LIMIT: code=0
	for base in SIZE:
		out.append(code%base)
		code/=base
	return out

static func price(slot:int,i:int)->int:
	if slot not in [1,2,3,4,5,7] or i<=0 or i>=SIZE[slot]: return 0
	if slot==1: return 0 if i<=8 else (25 if i<=12 else 50)
	if slot==7: return 0 if i<=4 else 65
	return [0,0,30,45,65,90][i]

static func owned(j,slot:int,i:int)->bool:
	return price(slot,i)==0 or j.data.get("locker28",{}).get("%d-%d"%[slot,i],false)==true

static func balance(j)->int:
	var n:int=90+j.xp()/2
	for s in [1,2,3,4,5,7]:
		for i in range(1,SIZE[s]):
			if price(s,i) and owned(j,s,i): n-=price(s,i)
	return maxi(0,n)

static func load_style(j,hat:int,gloves:int)->int:
	var parts:=unpack(int(j.data.get("style28",0)))
	parts[0]=hat
	parts[6]=gloves
	for s in [1,2,3,4,5,7]:
		if not owned(j,s,parts[s]): parts[s]=0
	return pack(parts)

var slot:=1
var candidate:=0
var mannequin:={}
var stage:Node3D
var shelf:Node3D
var last_item:=""
var saved:=0
var return_shop:=false
const ORDER:=[1,2,3,4,5,7,0,6]
func choices(panel:String)->Array:
	if panel=="shop": return ORDER.map(t)+[t(20),t(21),t(19)]
	if panel=="sets": return [t(10)+"  I",t(22)+"  I",t(10)+"  II",t(22)+"  II",t(10)+"  III",t(22)+"  III"]
	if panel=="replace": return [t(13),t(24)]
	if panel=="checkout": return [t(13),t(12)]
	var list:Array=ITEMS[slot].duplicate()
	if slot==7:
		list[1]=t(17)
		list[2]=t(18)
	elif slot!=1: list[0]=t(9)
	return list

func apply(app,i:int,buy:bool)->bool:
	var j=app.journal
	if slot not in [1,2,3,4,5,7] or i<0 or i>=SIZE[slot]: return false
	var locked:=not owned(j,slot,i)
	if locked and (not buy or balance(j)<price(slot,i)): return false
	var parts=unpack(saved)
	parts[slot]=i
	var before=j.snapshot()
	if locked:
		if not j.data.has("locker28"): j.data.locker28={}
		j.data.locker28["%d-%d"%[slot,i]]=true
	j.data.style28=pack(parts)
	if not j.commit(before): return false
	app.sync_outfit()
	return true

var save_index:=0
func preset(j,index:int)->int:
	var v=j.data.get("set28_"+str(index),-1)
	if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or v<0 or v>=LIMIT: return -1
	var parts=unpack(int(v))
	if parts[0] and j.progress()<Hats.required(parts[0]): return -1
	for s in [1,2,3,4,5,7]:
		if not owned(j,s,parts[s]): return -1
	return int(v)

func sets(app,n:int):
	var j=app.journal
	var index:=n/2
	var v:=preset(j,index)
	if n%2==1 and v>=0 and app.panel!="replace":
		save_index=n
		app.go("replace")
		return
	var before=j.snapshot()
	if n%2==1:
		j.data["set28_"+str(index)]=saved
	else:
		if v<0 or not app.glove_unlocked(unpack(v)[6]): return
		j.data.hat=unpack(v)[0]
		j.data.gloves=unpack(v)[6]
		j.data.style28=v
	if not j.commit(before): return
	if n%2==0:
		app.worn=int(j.data.hat)
		app.gloves(int(j.data.gloves))
		app.sync_outfit()
	app.go("sets",index*2)
	app.notice(t(16),t(16))

func select(app):
	var n:int=app.cursor
	match app.panel:
		"sets":
			sets(app,n)
			return
		"replace":
			if n==0: app.go("sets",save_index)
			else: sets(app,save_index)
			return
		"shop":
			if n==10: app.parent_menu()
			elif n==9: app.go("sets")
			elif n==8:
				return_shop=true
				app.gallery.open(app.world,app.crew,app.rig,app.room.guest,app.room.admin)
				app.go("mirror")
			else:
				slot=ORDER[n]
				return_shop=slot in [0,6]
				if slot==0: app.go("caps")
				elif slot==6: app.go("gloves",app.glove_id)
				else: app.go("try_on",unpack(saved)[slot])
			return
		"try_on":
			candidate=n
			if not owned(app.journal,slot,n):
				if balance(app.journal)<price(slot,n):
					app.notice(t(14),t(14))
				else: app.go("checkout")
				return
		"checkout":
			if n==0:
				app.go("try_on",candidate)
				return
	if apply(app,candidate,app.panel=="checkout"):
		app.go("try_on",candidate)
		app.notice(t(16),t(16))

func close():
	if is_instance_valid(stage): stage.free()
	stage=null
	last_item=""
	mannequin={}

func render(app)->Array:
	var n:int=app.cursor
	var j=app.journal
	var parts:=unpack(saved)
	var title:String=choices(app.panel)[n]
	var sub:=t(14)
	var caption:=""
	var focus:int=ORDER[n] if app.panel=="shop" and n<8 else slot
	if app.panel=="shop":
		sub="%02d / 11"%[n+1]
		caption=t(14)
	elif app.panel in ["sets","replace"]:
		var idx:int=save_index if app.panel=="replace" else n
		var code=preset(j,idx/2)
		if code>=0 and idx%2==0: parts=unpack(code)
		caption=t(23) if code<0 else ("✓" if code==saved else t(21))
		sub=t(21)+"    %d / 3"%(1+idx/2)
		focus=1
	else:
		var i:int=n if app.panel=="try_on" else candidate
		sub=t(slot)+"   %02d / %02d"%[i+1,SIZE[slot]]
		caption=t(11) if parts[slot]==i else (t(9) if i==0 and slot not in [1,7] else t(10))
		if not owned(j,slot,i):
			var cost:=price(slot,i)
			caption=t(12)+"   •   %d ◆"%cost if balance(j)>=cost else "%d ◆   •   "%cost+t(25)+" %d ◆"%(cost-balance(j))
		if app.panel=="checkout":
			sub=t(15)
			caption=choices("try_on")[candidate]+"   −%d ◆"%price(slot,i)
		parts[slot]=i
	if not is_instance_valid(stage):
		stage=Node3D.new()
		app.cam.add_child(stage)
		mannequin=app.crew.model(0,false)
		mannequin.root.reparent(stage,false)
		mannequin.tag.hide()
		var key:=OmniLight3D.new()
		key.position=Vector3(.34,.48,-.78)
		key.omni_range=2.3
		key.light_energy=.86
		stage.add_child(key)
		var bg=app.island.shape(stage,Vector3(.84,0,-2.62),Vector3(1.69,2.01,.035),"112539")
		bg.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for side in [-1,1]:
			app.island.shape(stage,Vector3(.833,side*.982,-2.58),Vector3(1.64,.015,.008),"cf8757")
		var back=app.island.shape(stage,Vector3(0,0,-2.85),Vector3(14,9,.03),"080e1a")
		back.material_override=back.material_override.duplicate()
		back.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var stamp:String=app.panel+str(focus)+"-"+str(n)
	if stamp!=last_item:
		last_item=stamp
		if is_instance_valid(shelf): shelf.free()
		shelf=Node3D.new()
		stage.add_child(shelf)
		if app.panel=="try_on":
			var count:int=SIZE[slot]
			for idx in count:
				var pos:=Vector3(-.568+(idx-(count-1)*.5)*minf(.109,.86/float(count-1)),-.022,-1.778)
				var tint:String="52677b"
				if slot==1 and idx: tint=COLORS[idx]
				elif slot in [2,3,4,5] and idx: tint=METAL[idx]
				elif slot==7: tint=["cb703c","777777","815032","222f40","3286ac","39fada","fbbc47","c892fd"][idx]
				var width:=.042 if count>10 else .079
				var chip=app.island.shape(shelf,pos,Vector3(width,.042 if idx!=n else .074,.003),tint)
				chip.material_override=chip.material_override.duplicate()
				chip.material_override.no_depth_test=true
				chip.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				chip.material_override.render_priority=9
				if idx==n:
					var underline=app.island.shape(shelf,pos+Vector3.DOWN*.054,Vector3(width,.007,.003),"fff0cf")
					underline.material_override=chip.material_override.duplicate()
					underline.material_override.albedo_color=Color("fff0cf")
	var a=mannequin
	app.crew.dress(a,pack(parts))
	a.root.rotation.y=PI+(.46 if focus==3 else -.24)
	if focus==7 and app.panel!="shop": a.root.rotation.y=-.43
	a.root.scale=Vector3.ONE*.65
	a.root.position=Vector3(.55,-.676,-1.81)
	return [t(8)+"   •   %d ◆"%balance(j),"‹  "+title+"  ›",sub,caption]

# Only rigid parts. Merge each attachment once and share across players.
static func mount(ink,a:Dictionary,index:int,value:int):
	var parent:Node3D=[a.head,a.elbows[0],a.chest,a.chest][index-2]
	var holder:=Node3D.new()
	parent.add_child(holder)
	var key:="outfit-%d-%d"%[index,value]
	var c:String=METAL[value]
	var dark:="142136"
	if not ink.rigid_cache.has(key):
		match index:
			2:
				for side in [-1,1]:
					var point:=Vector3(.099*side,.026,-.283)
					var w:=.186 if value in [3,5] else .154
					var h:=.074 if value==3 else .117
					var kind:="box" if value in [3,4] else "gem"
					var tilt:float=.15*side
					ink.shape(holder,point,Vector3(w,h,.04),c,kind).rotation.y=-tilt
					ink.shape(holder,point+Vector3.FORWARD*.014,Vector3(w-.022,h-.02,.036),dark if value!=4 else "316893",kind).rotation.y=-tilt
					ink.shape(holder,point+Vector3(-.026,.015,-.034),Vector3(.03,.009,.006),"befffa").rotation.z=.74
					ink.shape(holder,Vector3(.194*side,.046,-.175),Vector3(.017,.022,.216),c).rotation.y=.24*side
					if value==2: ink.shape(holder,point+Vector3.FORWARD*.039,Vector3(.037,.037,.01),c,"gem")
				ink.shape(holder,Vector3(0,.044,-.299),Vector3(.092,.017,.024),c)
			3:
				ink.shape(holder,Vector3(0,.285,0),Vector3(.287,.152,.287),dark,"pole")
				for y in [.21,.36]: ink.shape(holder,Vector3(0,y,0),Vector3(.29,.022,.29),c,"pole")
				var k:="box" if value in [2,3] else "pole"
				for j in 2:
					var d:=.15-.025*j
					ink.shape(holder,Vector3(0,.286,-.144-.021*j),Vector3(d,.03,d*2),[c,dark][j],k).rotation.x=PI/2
				for j in 3:
					ink.shape(holder,Vector3(.03*(j-1),.286,-.185),Vector3(.013,.035+.029*((j+value)%3),.007),c)
			4:
				for side in [-1,1]:
					ink.shape(holder,Vector3(.12*side,.164,-.22),Vector3(.033,.32,.034),c).rotation.z=-.84*side
				ink.shape(holder,Vector3(0,.022,-.257),Vector3(.125,.151,.059),dark,"gem")
				ink.shape(holder,Vector3(0,.022,-.286),Vector3(.085,.105,.032),c,"roof" if value in [2,3] else "gem")
				if value==1: ink.shape(holder,Vector3(0,.036,-.311),Vector3(.071,.018,.012),dark)
			5:
				var p:=Vector3(-.189,.109,-.219)
				ink.shape(holder,p,Vector3(.14,.14,.037),dark,"gem")
				for i in [3,2,2,2,1][value-1]:
					ink.shape(holder,p+Vector3.FORWARD*.024,Vector3(.028,.099,.009),c).rotation.z=[PI*i/3.,PI*i/2.+.78,PI*i/2.,PI*i/2.+.45,.78][value-1]
	ink.combine(holder,key)
	holder.get_child(0).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.visible=not a.get("far",false)
	return holder
