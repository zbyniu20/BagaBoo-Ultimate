extends RefCounted
const C=preload("res://scripts/charts80.gd")
const Screen=preload("res://scripts/screen80.gd")
const Coast=preload("res://scripts/coast.gd")
const Nav=preload("res://scripts/harbor_map.gd")
const APPS=["Map|Mapa","Fast travel|Szybka podróż","Missions|Misje","Crew|Ekipa","GPS","Monster Lab","Scanner|Skaner","Secrets|Tajemnice","Challenges|Wyzwania","Settings|Ustawienia","Camera|Aparat","Gallery|Galeria","Wallet|Portfel","Statistics|Statystyki","Flashlight|Latarka","Achievements|Osiągnięcia","Garage|Garaż","Properties|Nieruchomości","Contracts|Kontrakty","Market|Rynek","Radio","Messages|Wiadomości","Calls|Połączenia","Contacts|Kontakty","Events|Wydarzenia","Recovery|Ratunek"]
const Trial=preload("res://scripts/encounters107.gd")
const Echo=preload("res://scripts/echo96.gd")
const ROOT=["Archipelago|Archipelag","New campaign|Nowa kampania","Expeditions|Wyprawy","Workshop|Warsztat","Secrets|Tajemnice","Party games|Gry grupowe","Become the Monster","Scary GTA","Nightwire OS","Midnight|Północ","Expert|Ekspert","Diagnostics|Diagnostyka","Signal 59|Sygnał 59","Return|Wróć"]
const WEAR=["Off|Wyłączona","Wrist|Nadgarstek","Always|Zawsze"]
var v=preload("res://scripts/voyage80.gd").new()
var net=preload("res://scripts/mesh80.gd").new()
var nav=Nav.new()
var ui
var mini
var hud
var caption_back:MeshInstance3D
const LARGE_TEXT="Large captions|Większe napisy|Große Untertitel|Texto grande|Grands sous-titres|Grote tekst|Testo grande|Texto grande"
var page=""
var cur=0
var rows=[]
var stack=[]
var english=true
var mode=1
var role=0
var contact=0
var contacts=[]
var specimen86
var plinth86
var lab=0
var form=0
var style=0
var fragments=false
var gate=false
var stick=false
var key=0
var hold=0.
var delay=0.
var zoom=1.
var turn=0.
var dist=0.
var station=false
var temp=""
var lamp
var queue_shot=false
var photo_age=0.
var path=""
var pitch=0
var previous=""
var place=0
var ward=0
var toast_until=0.
var activity=-1
var mem=""
var level=0
var confirm=-1
var gps=null
var last_scene=0
var resume138=-1
func resume_option(a):
	if v.active or a.instrument: return -2
	if net.online or a.room.active or a.room.guest or v.land: return -1
	if a.city and a.journal.has("lock6"):
		for i in 3:
			if int(a.journal.data.get("grid109_"+str(i),0)): return 40+i
	if a.zone!=-1: return -1
	var rule=preload("res://scripts/signal120.gd")
	for i in range(2,rule.COUNT):
		if not rule.available(a.journal,i): continue
		for b in [1,2]:
			if a.journal.data.has("relay125_%d_%d"%[i,b]): return i
	if a.journal.data.has("signal120"):
		var k=int(a.journal.data.signal120)/2
		if k>0 and rule.available(a.journal,k): return k
	return 1

func help138(a):
	if a.instrument: return a.instrument.hint()
	if v.active: return localize(v.desc)
	if resume138>=40:
		var g=preload("res://scripts/blackout109.gd").new()
		g.setup(a.journal,resume138-40)
		return g.title(a)
	if resume138>0:
		for b in [1,2]:
			var progress=int(a.journal.data.get("relay125_%d_%d"%[resume138,b],0))
			if progress: return ("← " if b==1 else "→ ")+localize("Resume|Wznów")+"   %d"%progress
	return localize("Grip and release|Chwyć i puść")

const Lex165=preload("res://scripts/dictionary165.gd")
const Cues=preload("res://scripts/cues112.gd")
const Locale112=preload("res://scripts/locale_book.gd")
func localize(s):
	var arr=str(s).split("|")
	if english and Locale112.index>=2 and Cues.TEXT.has(arr[0]): return Cues.TEXT[arr[0]][Locale112.index-2]
	if english and Locale112.index>=2:
		if Lex165.TEXT.has(arr[0]): return Lex165.TEXT[arr[0]][Locale112.index-2]
		if Locale112.words.has(arr[0]): return Locale112.words[arr[0]]
	return arr[1] if not english and arr.size()>1 else arr[0]
func text(s): return localize(s)
# Break on spaces at the actual font width. No character is dropped. Keep
# named actions on the same line where possible, and honour authored breaks.
static func readable_lines(value:String,size:int,max_pixels:float)->String:
	var result:=PackedStringArray()
	var font:=ThemeDB.fallback_font
	for line in value.split("\n",false):
		if font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=max_pixels:
			result.append(line)
			continue
		var words:=line.split(" ",false)
		var row:=""
		for word in words:
			var candidate:=word if row.is_empty() else row+" "+word
			if not row.is_empty() and font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>max_pixels:
				result.append(row)
				row=word
			else: row=candidate
		result.append(row)
	return "\n".join(result)

# Timing labels change every tenth of a second. Cache line breaks and size,
# never the values. The bundled fallback uses tabular decimal figures.
var layouts117={}
func layout117(value:String,size:int,pixels:float):
	var pattern=""
	var digits=""
	for c in value:
		if c>="0" and c<="9":
			pattern+="8"
			digits+=c
		else: pattern+=c
	var key=str(size)+"|"+pattern
	if not layouts117.has(key):
		if layouts117.size()>=96: layouts117.clear()
		var wrapped=readable_lines(pattern,size,1.08/pixels)
		var font=ThemeDB.fallback_font
		var span=font.get_multiline_string_size(wrapped,HORIZONTAL_ALIGNMENT_LEFT,-1,size)
		layouts117[key]=[wrapped,span]
	var row=layouts117[key]
	var out=""
	var j=0
	for c in row[0]:
		if c=="8":
			out+=digits[j]
			j+=1
		else: out+=c
	return [out,row[1]]

func caption(a,value:String):
	var large:bool=a.setting("large_captions101")
	if hud.has_meta("last_caption") and hud.get_meta("last_caption")==value and hud.get_meta("large",false)==large: return
	hud.set_meta("last_caption",value)
	hud.set_meta("large",large)
	hud.font_size=52 if large else 44
	hud.pixel_size=.00084 if large else .00077
	var layout=layout117(value,hud.font_size,hud.pixel_size)
	hud.text=layout[0]
	var span:Vector2=layout[1]
	hud.pixel_size=minf(hud.pixel_size,1.08/maxf(1.,span.x))
	caption_back.mesh.size=span*hud.pixel_size+Vector2(.046,.026)

func mount(a):
	if ui: return
	ui=Screen.new()
	ui.mount(a.cam,false)
	mini=Screen.new()
	mini.mount(a.cam,true)
	hud=Label3D.new()
	a.cam.add_child(hud)
	hud.font_size=38
	hud.pixel_size=.00061
	hud.position=Vector3(0,-.224,-.84)
	hud.outline_size=10
	hud.outline_modulate=Color("050c16")
	hud.outline_render_priority=121
	hud.line_spacing=0
	caption_back=MeshInstance3D.new()
	caption_back.mesh=QuadMesh.new()
	caption_back.position.z=-.004
	caption_back.layers=1<<18
	caption_back.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ink=StandardMaterial3D.new()
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.no_depth_test=true
	ink.disable_fog=true
	ink.render_priority=120
	ink.albedo_color=Color("061221e8")
	caption_back.material_override=ink
	hud.add_child(caption_back)
	hud.modulate=Color("f7eac9")
	hud.no_depth_test=true
	hud.render_priority=122
	hud.layers=1<<18
	hud.hide()
	mode=clampi(int(a.journal.data.get("radar80",1)),0,2)
	fragments=a.journal.data.get("parts80")==true
	lab=clampi(int(a.journal.data.get("lab86",0)),0,255)
	ui.theme=clampi(int(a.journal.data.get("theme80",0)),0,2)
	path=a.journal.path+".snap.png"
func reset(a):
	if ui:
		ui.surface.hide()
		mini.surface.hide()
		hud.hide()
		if lamp: lamp.visible=false
	if page!="": close(a)
	if v.land or v.marker: v.leave(a)
	stack.clear()
	gps=null
	gate=true
	net.pinned=false
	net.travel=-1
	net.vote=-1
	hold=0.
func position(a):
	if v.land: return v.pos
	if a.city and not a.hunt: return a.city.pos
	if a.hunt and "pos" in a.hunt: return a.hunt.pos
	if a.walk: return a.walk.pos
	return a.rig.position-Vector3.UP*a.offset
func open(a,p="home"):
	if a.zone==0 or a.blocked or a.spatial_active() or a.checkin.locked and a.xr or a.panel not in ["","top","section","network","break"]: return
	mount(a)
	english=a.english
	if a.city: a.city.speed=0
	a.shade_motion(false)
	a.release_hands()
	stack=[]
	page=""
	gate=true
	a.hud.hide()
	a.wrist.suspend()
	go(a,p)
func drop_specimen():
	if specimen86 and is_instance_valid(specimen86.root): specimen86.root.free()
	specimen86=null
	if is_instance_valid(plinth86): plinth86.free()
	plinth86=null
func specimen(a):
	drop_specimen()
	var rig=preload("res://scripts/mantle85.gd").new()
	specimen86=rig.build(a,a.cam,{"id":1,"mask":0,"code":lab,"beast":true},form)
	var m=specimen86
	plinth86=Node3D.new()
	a.cam.add_child(plinth86)
	plinth86.position=Vector3(.756,0,-1.23)
	plinth86.rotation.y=-.543
	a.island.shape(plinth86,Vector3.ZERO,Vector3(.63,.89,.047),"12192b")
	for j in [-1,1]:
		a.island.shape(plinth86,Vector3(.294*j,0,.027),Vector3(.005,.83,.009),"4bbdbf")
		a.island.shape(plinth86,Vector3(0,.419*j,.027),Vector3(.59,.005,.009),"4bbdbf")
	a.island.combine(plinth86,"preview86")
	m.root.position=Vector3(.555,-.337,-.91)
	m.root.rotation.y=PI-.69
	m.root.scale=Vector3.ONE*.247
	for i in 2:
		m.palms[i].position=Vector3(.49*(i*2-1),.98,-.38)
		a.crew.solve_arm(m,i)
func close(a):
	drop_specimen()
	page=""
	stack.clear()
	gate=true
	a.down=true
	if a.xr:
		a.left_safe=false
		a.right_safe=false
	ui.surface.hide()
	if not v.land:
		a.hud.show()
		a.redraw()
func go(a,p,n=0,remember=true):
	if remember and page!="": stack.append([page,cur])
	page=p
	cur=n
	zoom=1.
	turn=0.
	temp=""
	confirm=-1
	ui.photo=null
	ui.pointer=Vector2(-1,-1)
	fill(a)
func back(a):
	if stack.is_empty(): close(a)
	else:
		var s=stack.pop_back()
		go(a,s[0],s[1],false)
func choices(a,list,k):
	for i in list.size(): rows.append(("✓ " if a.journal.has("voy80_%d_%d"%[k,i]) else "")+"%02d  "%[i+1]+localize(list[i]))
const HEAD165={
	"root":"Missions|Misje","signal120":"Signal 59|Sygnał 59","routes":"Expeditions|Wyprawy",
	"expert":"Expert|Ekspert","midnight":"Midnight|Północ","echo107":"Echo","relay111":"Relay|Sztafeta",
	"pilot110":"Pilot","grid109":"Blackout|Awaria","special110":"Raid +|Napad +","diagnostics":"Diagnostics|Diagnostyka",
	"again":"Personal best|Rekord","jobs":"Contracts|Kontrakty","cargo":"Workshop|Warsztat","secrets":"Secrets|Tajemnice",
	"games":"Party games|Gry grupowe","monster":"Monster|Potwór","maps":"Map|Mapa","shop":"Shop|Sklep",
	"city":"City life|Życie miasta","operations":"Special operations|Akcje specjalne","story":"Story|Fabuła",
	"orders":"Contracts|Kontrakty","raids":"Heists|Napady","settings":"Settings|Ustawienia",
	"cycle":"Challenges|Wyzwania","wallet":"Wallet|Portfel","awards":"Achievements|Osiągnięcia",
	"events":"Events|Wydarzenia","map":"Map|Mapa","travel":"Fast travel|Szybka podróż",
	"photo":"Photo|Zdjęcie","recover":"Recovery|Ratunek","setup92":"Setup|Ustawienia auta",
	"journal":"Story|Fabuła","lab":"Monster Lab","stats":"Statistics|Statystyki","crew":"Crew|Ekipa",
	"contacts":"Contacts|Kontakty","gallery":"Gallery|Galeria"}
func fill(a):
	drop_specimen()
	rows=[]
	ui.head="Nightwire   /   4.0"
	match page:
		"root":
			rows=ROOT.duplicate()
			if not a.journal.has("lock6"): rows[7]="◇ ?"
			if v.land: rows[-1]="Exit to station|Wyjdź na stację"
		"home":
			rows=APPS.duplicate()
			resume138=resume_option(a)
			if resume138!=-1:
				rows.append(localize("Resume|Wznów")+"  "+("%02d"%resume138 if resume138>0 and resume138<40 else "↻"))
				rows.append("Last clue|Ostatni trop")
				if resume138 in range(1,36): rows.append("Show gesture|Pokaż gest")
		"signal120":
			var rule=preload("res://scripts/signal120.gd")
			for i in rule.COUNT:
				var entry=localize(rule.Atlas.PATHS[i][int(a.english)]) if rule.available(a.journal,i) else "◇ ?"
				var marks=int(a.journal.has("signal_end_%d_1"%i))+int(a.journal.has("signal_end_%d_2"%i))
				rows.append("%02d   "%i+entry+("   ◆".repeat(marks) if marks else ""))
		"routes": choices(a,C.ROUTES,1)
		"expert":
			for i in 36: rows.append(("★ " if a.journal.has("expert94_"+str(i)) else "")+localize(C.ROUTES[i]))
		"midnight":
			for i in 3:
				var count=0
				for e in 3: count+=int(a.journal.has("end97_%d_%d"%[i,e]))
				rows.append(localize(Echo.TITLES[i])+"  %d/3"%count)
			rows.append("Last Train|Ostatni pociąg")
			rows.append("Echo • 6")
			rows.append("Relay • E1|Sztafeta • E1")
			rows.append("Pilot • 12")
		"echo107":
			for i in 6: rows.append(localize(Trial.Atlas.WORLD[i][1]+"|"+Trial.Atlas.WORLD[i][0]))
		"relay111":
			for i in 12: rows.append(("✓ " if a.journal.has("relay111_"+Trial.tag(i)) else "")+Trial.tag(i))
		"pilot110":
			for i in 12: rows.append(str(i+1)+"   "+localize(preload("res://scripts/pilot110.gd").EXTRA[i%3]))
		"grid109":
			for i in 3:
				var flow=preload("res://scripts/blackout109.gd").new()
				flow.setup(a.journal,i)
				rows.append(flow.title(a))
				var done=int(a.journal.data.get("outcome109_"+str(i),0))
				if flow.state: rows[-1]="↻ "+rows[-1]
				if done in range(3,7): rows[-1]+=" ✓ "+localize(flow.Harbor.ENDS[i][done-3])+" %ds"%flow.Harbor.seconds(a.journal,i)
		"special110": rows=["Convoy|Konwój","Witness|Świadek","Power|Zasilanie"]
		"diagnostics":
			rows=[ProjectSettings.get_setting("application/config/version","dev"),"FPS   "+str(Engine.get_frames_per_second()),"RAM   %d MiB"%(OS.get_static_memory_usage()/1048576),"Draw   %d"%RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]
			if a.has_method("direct_menu82"):
				rows+=["RTC   "+("✓" if FileAccess.file_exists("res://addons/webrtc/webrtc.gdextension") else "—"),"Host   "+str(a.direct.coordinator),"Voice   %d / %d"%[a.speech.played,a.speech.dropped],"Retry   "+str(a.direct.migrations),localize(a.updates99.status)]
		"again": rows=["Personal best|Pobij rekord","Reverse • 75% time|Od tyłu • 75% czasu"]
		"jobs":
			for i in 60: rows.append(("◆ " if a.journal.has("courier101_"+str(i)) else ("✓ " if a.journal.has("voy80_2_"+str(i)) else ""))+localize(C.DISTRICTS[i%12])+"  "+str(i/12+1))
		"cargo":
			for f in C.FAMILY:
				for x in C.ITEMS: rows.append(localize(f)+" / "+localize(x))
		"secrets":
			for i in 50: rows.append(("✓ " if a.journal.has("voy80_4_"+str(i)) else "")+"◇ %02d   "%[i+1]+localize(C.DISTRICTS[i%12]))
		"games": choices(a,C.GAMES,8)
		"monster":
			rows=["Play|Graj",["Random|Losowo","Monster|Potwór","Runner|Uciekinier"][role],C.MON[form],C.PARTY[style],"Parts|Części","Vote|Głosuj","Shop|Sklep","Host round|Runda hosta","Monster Lab"]
		"lab":
			specimen(a)
			rows=[]
			for i in 4:
				var value=(lab>>(2*i))&3
				var caption=["Fur|Futro","Horns|Rogi","Glow|Blask","Power|Moc"][i]
				var options=[["Ruby|Rubin","Ocean","Iris|Irys","Jade|Jadeit"],["Crescent|Sierp","Wings|Skrzydła","Spire|Iglica","Reef|Rafa"],["Amber|Bursztyn","Ice|Lód","Flame|Ogień","Lime|Limonka"],preload("res://scripts/mantle85.gd").SKILLS]
				rows.append(localize(caption)+"   /   "+localize(options[i][value]))
			rows.append("Save|Zapisz")
			for i in 3:
				if a.journal.has("dye98_"+str(i)): rows.append("★ "+localize(Echo.TITLES[i]))
		"maps": rows=C.ROOMS.duplicate()
		"shop": rows=C.MON.duplicate()
		"city": rows=["Story|Fabuła","Contracts|Kontrakty","Heists|Napady","Garage|Garaż","City life|Życie miasta","Nightwire","Fast travel|Szybka podróż","Cancel job|Przerwij misję","Special operations|Akcje specjalne","Setup|Ustawienia auta","Blackout|Awaria","Raid +|Napad +"]
		"setup92":
			rows=["Stock|Fabryczne","City • brakes +14%|Miasto • hamulce +14%","Sprint • speed +4.5%|Sprint • prędkość +4,5%"]
		"operations":
			for i in 12: rows.append(("✓ " if a.journal.has("voy80_6_"+str(40+i)) else "")+localize(preload("res://scripts/cases81.gd").NAMES[i]))
		"story": choices(a,C.STORY,5)
		"orders":
			for i in 40: rows.append(localize(C.JOB[i%8])+"  "+str(i/8+1))
		"raids": rows=C.DISTRICTS.duplicate()
		"map": rows=["+","−","↶","↷","PIN","GPS"]
		"travel","gps":
			if a.city and not a.hunt:
				for i in 9: rows.append(Coast.NAMES[i][int(english)])
				rows+=["Garage|Garaż"]
				for i in 9:
					if a.street.life.blocks.tier(a.journal,i)>0: rows.append("⌂ "+str(i+1))
			elif a.zone==-1 and not v.game:
				for i in 12: rows.append(("✓ " if known(a,i) else "· ")+localize(C.DISTRICTS[i]))
			else: rows=["Unavailable|Niedostępne"]
		"settings": rows=[localize("Radar|Mapa")+" • "+localize(WEAR[mode]),"Theme|Motyw","−","+","Parts|Części","Spin map|Obracaj mapę",LARGE_TEXT.split("|")[a.Lang.index]+" • "+a.on_off(a.setting("large_captions101"))]
		"cycle":
			var today=int(Time.get_unix_time_from_system()/86400)
			rows=[localize("Daily|Dziś")+" / "+localize(C.ROUTES[today%36]),localize("Weekly|Tydzień")+" / "+localize(C.GAMES[(today/7)%25]),localize(Echo.TITLES[today%3])+"   +125 XP"]
		"photo": rows=["Photo|Zdjęcie","Selfie"]
		"album":
			rows=["Photo|Zdjęcie"]
			if FileAccess.file_exists(path):
				var image=Image.load_from_file(path)
				if image and not image.is_empty(): ui.photo=ImageTexture.create_from_image(image)
		"crew","contacts":
			rows=["Crew & voice|Ekipa i głos","Share position|Pokaż pozycję","Join vote|Głosuj na podróż","Join job|Dołącz do akcji"]
			contacts=net.peers.keys()
			contacts.sort()
			for i in contacts:
				var nick="#"+str(i)
				if a.has_method("direct_menu82"):
					var room=a.direct
					nick=("★ " if room.friends90.has(i) else "◆ ")+room.names.get(i,nick)+("  !" if room.incoming90.has(i) else "")
				rows.append(nick)
		"person90":
			var room=a.direct
			ui.head=room.names.get(contact,"#"+str(contact))
			rows=["Track|Śledź","Invite|Zaproś","Accept|Akceptuj","Decline|Odrzuć","Meet here|Zbiórka","Help|Pomocy","Ready|Gotów","Thanks|Dzięki","Unblock|Odblokuj" if room.blocked90.has(contact) else "Block|Blokuj","Exit car|Wysiądź" if room.driver92 or room.rider92 else "Ride together|Jedź razem"]
		"journal":
			for i in 20:
				if a.journal.has("voy80_5_"+str(i)): rows.append(localize(C.STORY[i]))
		"stats","awards":
			for k in range(1,10):
				var count=0
				for i in [0,36,60,100,50,20,52,12,25,12][k]:
					if a.journal.has("voy80_%d_%d"%[k,i]): count+=1
				rows.append(localize(["",ROOT[1],ROOT[2],ROOT[3],ROOT[4],"Story|Fabuła",APPS[18],"Heists|Napady",ROOT[5],ROOT[6]][k])+"  "+str(count))
		"wallet": rows=["XP  "+str(a.journal.xp()),"◆   "+str(a.shop.balance(a.journal)),"$   "+str(a.city.coins if a.city else int(a.journal.data.garage[3]) if a.journal.data.get("garage",[]).size()==6 else 0)]
		"events": rows=C.EVENTS.duplicate()
		"recover": rows=["Cancel|Anuluj","Return|Wróć"]
	if not rows: rows=["—"]
	rows=rows.map(localize)
	cur=posmod(cur,rows.size())
	if page not in ["home","person90"]:
		ui.head="NW   /   "+localize(HEAD165.get(page,"Nightwire")).to_upper()
	refresh(a)
func known(a,i):
	if a.city: return i==9 or i>=10 or a.journal.has("ward80_"+str(i))
	return i==0 or a.journal.has("port80_"+str(i))
func redraw_map(a,s):
	s.loc=position(a)
	s.area=1 if v.at_sea() else (2 if a.city and not a.hunt else 0)
	s.bearing=a.cam.global_rotation.y
	s.yaw=s.bearing if s.small and not a.journal.data.get("north80",false) else (0. if s.small else turn)
	s.focus=s.loc
	s.extent=64. if s.area else 24.
	if not s.small:
		if zoom<=1 and s.area:
			s.focus=Vector3.ZERO if s.area==1 else Vector3(0,0,-192)
		s.extent=([34.,370.,465.][s.area])/zoom
	s.visited=[]
	s.tags=[]
	s.roads=[]
	s.point=v.goal if v.active and not v.game else gps
	if v.game and v.kind==8: s.point=v.game.target
	if a.street and a.street.shared.live:
		var shared=a.street.shared
		if shared.escort: s.tags.append(shared.endpoint)
		if a.street.life.event.active: s.tags.append(a.street.life.event.target)
		for car in a.street.life.law.cars:
			if car.body.visible: s.tags.append(car.body.position)
	if v.at_sea() and v.event==5 and v.side_task>=0: s.tags.append(C.site(v.side_task))
	if s.area==1:
		for i in 12:
			if known(a,i): s.visited.append(i)
	elif s.area==2:
		if s.point!=null: s.roads=nav.path(a.city,s.point)
		for p in a.map_crew():
			if p is Vector3: s.tags.append(p)
	elif a.walk: s.roads=a.walk.points.slice(0,mini(a.walk.count+2,a.walk.points.size()))
	elif a.hunt and "graph" in a.hunt and a.hunt.has_method("center"):
		for cell in a.wrist.visited:
			if a.hunt.graph.has(cell): s.tags.append(a.hunt.center(cell))
	for q in net.peers.values():
		if net.same(v,q):
			s.tags.append(q.pos)
			if q.pinned: s.tags.append(q.pin)
func refresh(a):
	ui.people=net.roster.size()+1 if net.online else 0
	ui.time=Time.get_time_string_from_system().left(5)
	ui.items=rows
	ui.choice=cur
	ui.launcher=page=="home"
	ui.map=page=="map"
	ui.help=localize("Stick • A select • B back|Gałka • A wybór • B wstecz") if a.xr else localize("Arrows  /  Enter  /  Esc|Strzałki  /  Enter  /  Esc")
	var d=rows[cur]
	if ui.map:
		redraw_map(a,ui)
		d+="    •    "+localize("Zoom, rotate, pin, navigate|Skala, obrót, znacznik, GPS")
	var activities={"routes":1,"jobs":2,"secrets":4,"story":5,"orders":6,"raids":7}
	if activities.has(page):
		var key="voy80_%d_%d"%[activities[page],cur]
		if a.journal.data.has("time_"+key):
			d+=("  L " if page=="raids" else "   ")+"★".repeat(int(a.journal.data.get("medals_"+key,0)))+"  %.1fs"%(float(a.journal.data["time_"+key])*.01)
	if page=="home": d+="\n"+localize("Crew|Ekipa")+"  •  "+str(net.roster.size()+1) if net.online else "\n"+localize("Solo  •  Station 59|Solo  •  Stacja 59")
	if page=="home" and cur>=26: d=rows[cur]+"\n"+help138(a)
	if page=="root": d+="\n"+localize("V / hold left stick • Nightwire|V / przytrzymaj lewą gałkę • telefon")
	if page=="raids" and a.journal.data.has("time_foot101_"+str(cur)):
		d+="\nR "+"★".repeat(int(a.journal.data.get("medals_foot101_"+str(cur),0)))+"  %.1fs"%(float(a.journal.data["time_foot101_"+str(cur)])*.01)
	if page=="jobs" and cur in range(60):
		var script101=preload("res://scripts/courier101.gd")
		d+="\n◆ "+script101.TASKS[cur/12][script101.Lang.index]+("   ✓" if a.journal.has("courier101_"+str(cur)) else "   +60 XP")
	if page=="relay111":
		d+="   %d/3"%(1+Trial.resume_leg(a.journal,cur))
		for k in Trial.itinerary(cur): d+="  /  "+localize(Trial.Atlas.WORLD[k][int(a.english)])
	if page=="echo107": d+="  /  "+localize(Trial.ACTS[cur])
	if page=="midnight" and cur<4:
		d+="\n"+localize(["Look at the warden to stop it|Zatrzymaj strażnika wzrokiem","Stand still to hide|Stań bez ruchu, by się ukryć","A on green, once per cycle|A na zielonym raz na cykl","M _ R A  /  59   •   "+str(a.journal.total("train105_"))+"/3"][cur])
	if page=="expert": d+="\n"+localize("Bonus lock • follow the sequence|Dodatkowy zamek • powtórz sekwencję")
	if page=="diagnostics" and cur==8: d+="\n"+localize("QuestLoad • open itch.io|QuestLoad • otwórz itch.io" if a.updates99.link else "Signed channel|Podpisany kanał")
	if page=="setup92": d+="\n"+localize(["Balanced|Zbalansowane","−6% speed  •  +10% turn|−6% prędkość  •  +10% skręt","−8% brakes  •  −9% turn|−8% hamulce  •  −9% skręt"][cur])
	if page=="lab":
		d+= "\n"+localize(["Burst • stronger dash|Zryw • szybszy start","Sonar • nearest runner|Sonar • odległość do gracza","Glide • sprint +1.25s|Ślizg • bieg +1,25 s","Cooldown −1.5s|Odnowienie −1,5 s"][lab>>6])
	if page=="person90" and a.direct.incoming90.has(contact): d+="\n"+localize(a.direct.NOTES90[a.direct.incoming90[contact][0]])
	if page=="monster": d+="\n"+localize("Parts|Części")+"   "+("ON" if fragments else "OFF")+"   •   "+localize(C.ROOMS[place])
	if page=="travel": d+="\n"+localize("Visited • travel|Odkryto • podróż" if known(a,cur) else "Find the hub first|Odkryj najpierw punkt")
	if page=="journal" and a.journal.has("voy80_5_"+str(cur)): d=localize(C.NOTES[cur])
	if page=="story": d+="\n"+localize(C.NOTES[cur] if a.journal.has("voy80_5_"+str(cur)) else "Follow the gold beacon|Podążaj za złotym światłem")
	if page=="games": d+="\n"+localize(preload("res://scripts/arena80.gd").TASK[cur])
	if page=="shop":
		d+="\n"+localize(preload("res://scripts/arena80.gd").POWER[cur])+("   •  8s → 6s / 50 XP" if not a.journal.has("power80_"+str(cur)) else "  ✓")
	if page=="again" and cur==1: d+="\n"+localize("New actions • first bonus +85 XP|Nowe zadania • pierwszy raz +85 XP")
	if page=="events": d+="\n"+(localize(C.EVENTS[v.event]) if v.at_sea() else localize("Archipelago|Archipelag"))
	if page=="crew" and net.peers.has(net.host): d+="\n"+str(net.peers[net.host].travel+1)
	ui.detail=temp if temp!="" else d
	ui.update_screen()
func wait_msg(s="Open the city first|Wejdź najpierw do miasta"):
	temp=localize(s)
	ui.detail=temp
	ui.update_screen()
func begin(a,k,n):
	if k==9 and net.online and net.me==net.host: n=net.winner(n)
	if k in [5,6,7]:
		if not a.city or a.hunt: wait_msg(); return
		if a.has_method("direct_menu82") and a.direct.driver92: wait_msg("Exit the car|Najpierw wysiądź"); return
		if k==5 and n>0 and not a.journal.has("voy80_5_"+str(n-1)): wait_msg("Finish the previous chapter|Ukończ poprzedni rozdział"); return
	elif a.zone!=-1:
		wait_msg("Return to Station 59|Wróć na Stację 59")
		return
	if v.start(a,k,n):
		if k: net.travel=-1
		gps=null
		if v.game:
			v.game.style=style
			v.game.mode=k
			if net.online and net.me!=net.host: v.game.selected=false
			v.game.form=form
			v.game.lab=lab
			v.game.enhanced=a.journal.has("power80_"+str(form))
			v.game.role=role
			v.game.can_show=fragments
			v.game.joining=12. if net.online else 2.
		if a.panel!="network" and not v.land: a.go("")
		close(a)
	else: wait_msg("Finish the current activity first|Najpierw zakończ aktywność")
func old(a,id):
	if v.land or a.room.guest or net.online or a.hunt: wait_msg("Solo • finish the activity|Solo • zakończ aktywność"); return
	if id is int and not a.city: wait_msg(); return
	close(a)
	if id is int:
		a.street.night.page=id
		a.go("handset")
	else: a.go(id)
func travel(a,n,only_pin=false):
	if v.game or v.story96 or a.hunt or (a.zone!=-1 and not a.city): wait_msg("Unavailable|Niedostępne"); return
	var target
	if a.city:
		if n==9: target=Vector3.ZERO
		elif n>=10:
			if n-10>=9 or a.street.life.blocks.tier(a.journal,n-10)==0: return
			target=Nav.point(Nav.tile(a.street.life.blocks.homes[n-10]))
		else: target=Nav.point(Nav.tile(Coast.SPOTS[n]))
	else: target=C.centre(n)
	if only_pin:
		gps=target
		net.pin=target
		net.pinned=true
		close(a)
		return
	if not known(a,n): wait_msg("Visit this hub first|Odkryj ten punkt"); return
	if v.active or (a.city and (not v.safe(a) or absf(a.city.speed)>.15)):
		wait_msg("Travel blocked during a job or chase|Podróż zablokowana podczas akcji")
		return
	if net.online:
		if n>=10 and a.city: wait_msg("Private address|Prywatny adres"); return
		if not net.consent(n,Time.get_ticks_msec()):
			wait_msg("Vote • confirm again in 15 s|Głos • potwierdź ponownie w 15 s")
			return
	if a.city:
		if not Coast.passage(target,a.city.foot,a.city.flooded): wait_msg("Closed street|Zamknięta ulica"); return
		a.city.pos=target
		a.city.speed=0
		a.world.coast.update(target)
	elif not v.land:
		begin(a,0,n)
		return
	else:
		v.pos=target
		v.land.update_detail(n)
		a.rig.position=v.pos+Vector3.UP*a.offset
	gps=null
	a.release_hands()
	close(a)
func choose(a):
	temp=""
	match page:
		"root":
			match cur:
				0: begin(a,0,0)
				1,2,3,4,5,6: go(a,["","routes","jobs","cargo","secrets","games","monster"][cur])
				7:
					if a.city: go(a,"city")
					elif not a.journal.has("lock6"): wait_msg("Locked • follow the rumours|Blokada • odszukaj tropy")
					elif a.zone==-1 and not net.online and not a.room.guest:
						close(a)
						a.enter(36)
					else: wait_msg("Use the existing port lobby|Użyj poczekalni portu")
				8: go(a,"home")
				9: go(a,"midnight")
				10: go(a,"expert")
				11: go(a,"diagnostics")
				12: go(a,"signal120")
				13:
					close(a)
					if v.land:
						v.leave(a)
						if not net.online: a.go("top")
		"signal120":
			var k=cur
			if a.zone!=-1 or a.room.active or a.room.guest or net.online or v.land:
				wait_msg("Station 59 • solo|Stacja 59 • solo")
				return
			if not preload("res://scripts/signal120.gd").available(a.journal,k):
				wait_msg("◇ ?")
				return
			close(a)
			a.start_signal(k)
		"home":
			match cur:
				26,27,28:
					if cur==27:
						wait_msg(help138(a))
						return
					var k=resume_option(a)
					if k<0: close(a)
					elif k>=40:
						if not v.active:
							begin(a,6,k-40)
							if page=="": v.start_grid(a,k-40)
					else:
						var teach=cur==28
						close(a)
						a.start_signal(k)
						if a.instrument: a.instrument.demo=teach
				0,1,2,3,4,5,7,8,9,10,11,12,13,15,18,21,23,24,25:
					go(a,["map","travel","root","crew","gps","monster","","secrets","cycle","settings","photo","album","wallet","stats","","awards","","","orders","","","journal","","contacts","events","recover"][cur])
				6:
					if v.at_sea():
						var near=INF
						for j in 80:
							var p=C.site(j)
							if v.pos.distance_to(p)<near: gps=p;near=v.pos.distance_to(p)
						wait_msg("%d m"%near)
					else: old(a,2)
				14:
					if not lamp:
						lamp=SpotLight3D.new()
						a.cam.add_child(lamp)
						lamp.spot_range=13.
						lamp.light_energy=3.
						lamp.visible=false
					lamp.visible=not lamp.visible
					wait_msg("ON" if lamp.visible else "OFF")
				16:
					if a.city: old(a,"garage")
					else: wait_msg()
				17: old(a,5)
				19:
					if a.zone==-1 and not v.land: old(a,"shop")
					else: wait_msg("Station 59|Stacja 59")
				20: old(a,8)
				22: old(a,11)
		"diagnostics":
			if cur==8 and a.has_method("direct_menu82"):
				if a.updates99.link: OS.shell_open(a.updates99.link)
				else: a.updates99.check()
			fill(a)
		"midnight":
			if cur<3: begin(a,10,cur)
			elif cur==3: begin(a,11,0)
			else: go(a,["echo107","relay111","pilot110"][cur-4])
		"echo107","relay111":
			if a.zone!=-1 or net.online or a.room.active or a.room.guest or v.land:
				wait_msg("Station 59 • solo|Stacja 59 • solo")
				return
			var index=cur
			var relay=page=="relay111"
			close(a)
			if relay:
				var stage=Trial.resume_leg(a.journal,index)
				a.open_echo(Trial.itinerary(index)[stage],index,stage)
			else: a.open_echo(index)
		"pilot110":
			begin(a,2,cur)
			if page=="": v.extra110=preload("res://scripts/pilot110.gd").new()
		"grid109","special110":
			if net.online or not a.city or not a.journal.has("lock6") or a.street.shared.live:
				wait_msg("Solo")
				return
			var grid=page=="grid109"
			var index=cur
			begin(a,6 if grid else 7,index)
			if page=="":
				if grid: v.start_grid(a,index)
				else: v.heist101.special=true
		"expert":
			var index=cur
			begin(a,1,index)
			if page=="": v.expert=true
		"setup92":
			if a.city and absf(a.city.speed)<.5 and not a.city.road35 and not v.active and not a.city.job:
				var backup=a.journal.snapshot()
				a.journal.data.preset92=cur
				if a.journal.commit(backup): a.city.response92=cur; back(a)
				else: wait_msg("Save failed|Błąd zapisu")
			else: wait_msg("Park first|Najpierw zaparkuj")
		"operations": begin(a,6,40+cur)
		"again":
			var id=stack.back()[1]
			var remix=cur==1
			begin(a,1,id)
			if remix and page=="": v.reverse_run(a)
		"routes","jobs","cargo","secrets","games","story","orders","raids":
			if page=="routes" and a.journal.has("voy80_1_"+str(cur)):
				go(a,"again")
				return
			begin(a,{"routes":1,"jobs":2,"cargo":3,"secrets":4,"games":8,"story":5,"orders":6,"raids":7}[page],cur)
		"city":
			match cur:
				0,1,2,6: go(a,["story","orders","raids","","","","travel"][cur])
				3: old(a,"garage")
				4: old(a,"life34")
				8: go(a,"operations")
				9: go(a,"setup92")
				10: go(a,"grid109")
				11: go(a,"special110")
				5: old(a,-1)
				7:
					if v.in_city(): v.leave(a)
					close(a)
		"lab":
			if cur>=5:
				var unlocked=[]
				for i in 3:
					if a.journal.has("dye98_"+str(i)): unlocked.append(i)
				if cur-5<unlocked.size():
					lab=(lab&192)|[17,43,6][unlocked[cur-5]]
					fill(a)
			elif cur<4:
				var shift=cur*2
				lab=(lab&~(3<<shift))|((((lab>>shift)+1)&3)<<shift)
				fill(a)
			else:
				var before=a.journal.snapshot()
				a.journal.data.lab86=lab
				if a.journal.commit(before): back(a)
				else: wait_msg("Save failed|Błąd zapisu")
		"monster":
			match cur:
				8: go(a,"lab"); return
				0: begin(a,9,place)
				1: role=(role+1)%3
				2: form=(form+1)%10
				3: style=(style+1)%4
				4: toggle_parts(a)
				5: go(a,"maps"); return
				6: go(a,"shop"); return
				7:
					if net.peers.has(net.host) and net.peers[net.host].kind in [8,9] and net.peers[net.host].active and not net.peers[net.host].board:
						var q=net.peers[net.host]
						begin(a,q.kind,q.id)
					else: wait_msg("No host round|Brak rundy hosta")
					return
			if page!="": fill(a)
		"maps":
			place=cur
			net.vote=cur
			back(a)
		"shop":
			var j=a.journal
			if int(j.data.get("xp",0))<50 or j.has("power80_"+str(cur)): return
			var before=j.snapshot()
			j.data.xp-=50
			j.data.marks["power80_"+str(cur)]=true
			if j.commit(before): fill(a)
		"map":
			if cur<2: zoom=clampf(zoom*(1.4 if cur==0 else .7),.7,6.)
			elif cur<4: turn+=.4 if cur==2 else -.4
			elif cur==4: net.pin=position(a); net.pinned=true; temp="✓"
			else: go(a,"gps"); return
			refresh(a)
		"travel","gps": travel(a,int(rows[cur].split(" ")[1])+9 if cur>=10 and a.city else cur,page=="gps")
		"settings":
			match cur:
				0: mode=(mode+1)%3; a.journal.data.radar80=mode
				1: ui.theme=(ui.theme+1)%3; a.journal.data.theme80=ui.theme
				2,3: ui.surface.scale=Vector3.ONE*clampf(ui.surface.scale.x+(.07 if cur==3 else -.07),.74,1.14)
				4: toggle_parts(a)
				5: a.journal.data.north80=not a.journal.data.get("north80",false)
				6:
					var before=a.journal.snapshot()
					a.journal.data.large_captions101=not a.setting("large_captions101")
					if not a.journal.commit(before): wait_msg("Save failed|Błąd zapisu")
					if v.story96 and v.land: v.story96.readability(a,v)
					delay=0.
					fill(a)
					return
			a.journal.save()
			fill(a)
		"cycle":
			var day=int(Time.get_unix_time_from_system()/86400)
			if cur==2: begin(a,10,day%3)
			elif cur: begin(a,8,(day/7)%25)
			else: begin(a,1,day%36)
		"crew","contacts":
			if not cur and not v.land and (a.zone==-1 or (a.has_method("direct_menu82") and a.city and not a.hunt)):
				close(a)
				a.go("network")
			elif cur==1: net.pinned=true; net.pin=position(a); wait_msg("✓")
			elif cur==2 and net.peers.has(net.host) and net.peers[net.host].travel>=0: travel(a,net.peers[net.host].travel)
			elif cur==3:
				var host=net.peers.get(net.host,{})
				if host and host.kind in [5,6,7] and host.active and host.step==0: begin(a,host.kind,host.id)
				else: wait_msg("Wait for a new job|Poczekaj na nową akcję")
			elif cur>=4 and cur-4<contacts.size():
				contact=contacts[cur-4]
				var q=net.peers.get(contact)
				if q and a.has_method("direct_menu82"): go(a,"person90")
				elif q and net.same(v,q): gps=q.pos; close(a)
		"person90":
			var room=a.direct
			var q=net.peers.get(contact)
			if not q or not room.ready: back(a); return
			if cur==0:
				if net.same(v,q): gps=q.pos; close(a)
				else: wait_msg("Different map|Inna mapa")
				return
			if cur==8:
				if room.blocked90.has(contact):
					room.blocked90.erase(contact)
					if a.speech.muted.has(contact): a.speech.mute(contact)
				else:
					room.blocked90[contact]=true
					if not a.speech.muted.has(contact): a.speech.mute(contact)
					room.friends90.erase(contact)
					room.outgoing90.erase(contact)
					room.incoming90.erase(contact)
					if room.driver92==contact or room.rider92==contact:
						room.driver92=0
						room.rider92=0
				fill(a)
				return
			var kind=[-1,0,1,2,3,4,5,6,-1,7][cur]
			if cur==2 and room.incoming90.get(contact,[0])[0]==7: kind=8
			if cur==9 and (room.driver92 or room.rider92):
				room.send90(maxi(room.driver92,room.rider92),9)
				fill(a)
				return
			if kind in [7,8] and (not a.city or a.hunt or v.active or a.city.pos.distance_to(q.pos)>3.5 or absf(a.city.speed)>1. or absf(q.get("speed",10.))>1. or a.city.foot!=(kind==7) or q.get("foot",false)!=(kind==8)):
				wait_msg("Stop nearby • one on foot|Stańcie blisko • jeden pieszo")
				return
			if room.send90(contact,kind): wait_msg("Sent|Wysłano")
			else: wait_msg("Unavailable or expired|Niedostępne lub wygasło")
		"photo": shoot(a,cur==1)
		"recover":
			if not cur: back(a)
			elif v.at_sea() and not v.active: travel(a,0)
			elif a.city and not v.active and v.safe(a) and not net.online: travel(a,9)
			else: wait_msg("Unavailable during play|Zablokowane podczas gry")
func toggle_parts(a):
	fragments=not fragments
	if v.game: v.game.can_show=fragments
	a.journal.data.parts80=fragments
	a.journal.save()

func shoot(a,selfie):
	if queue_shot or DisplayServer.get_name()=="headless": return
	queue_shot=true
	var frame=SubViewport.new()
	frame.size=Vector2i(832,480)
	frame.render_target_update_mode=SubViewport.UPDATE_ONCE
	a.add_child(frame)
	var camera=Camera3D.new()
	frame.add_child(camera)
	camera.global_transform=a.cam.global_transform
	camera.cull_mask=1
	if selfie:
		camera.global_position-=a.cam.global_basis.z*2.35
		camera.look_at(a.cam.global_position-Vector3.UP*.28)
	var clone=null
	if selfie:
		var actor=a.crew.model(1,false)
		clone=actor.chest.get_parent()
		if clone==a.crew or clone==null: clone=actor.chest
		if not clone.get_parent(): a.add_child(clone)
		clone.global_position=a.cam.global_position-Vector3.UP*1.52
		actor.head.position=Vector3.UP*1.52
		actor.head.rotation.y=a.cam.global_rotation.y
		actor.chest.rotation.y=actor.head.rotation.y
		actor.chest.position=Vector3.UP*1.004
		actor.tag.hide()
		for i in 2:
			actor.palms[i].position=clone.to_local(a.hands[i].global_position) if a.xr and a.hands[i].visible else actor.head.basis*Vector3((2*i-1)*.52,1.21,-.37)
			a.crew.solve_arm(actor,i)
	var weak=weakref(a)
	await RenderingServer.frame_post_draw
	queue_shot=false
	if not weak.get_ref() or not is_instance_valid(frame): return
	var image=frame.get_texture().get_image()
	frame.queue_free()
	if is_instance_valid(clone): clone.queue_free()
	if image and not image.is_empty() and image.save_png(path)==OK:
		if page=="photo": go(a,"album")
	elif page=="photo": wait_msg("Camera failed|Błąd aparatu")
func keypress(a,k):
	if k==KEY_V:
		if page!="": close(a)
		else: open(a)
		return true
	if page=="" and not v.land: return false
	if page!="":
		if k in [KEY_ESCAPE,KEY_TAB]: back(a)
		elif k in [KEY_ENTER,KEY_SPACE]: choose(a)
		elif k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
			var jump=3 if page=="home" else 2
			cur=posmod(cur+{KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-jump,KEY_DOWN:jump}[k],rows.size())
			temp=""
			refresh(a)
	elif k in [KEY_ESCAPE,KEY_TAB]: open(a,"root")
	elif k in [KEY_LEFT,KEY_RIGHT]: v.yaw+=a.snap_angle()*(1 if k==KEY_LEFT else -1)
	return true
func world_input(a,grips,tracked):
	var h=[]
	var g=[]
	for i in 2:
		var d=a.input_hand(i).position if a.xr and tracked[i] else Vector3(.26*(2*i-1),1.25,-.6)
		h.append(a.rig.global_transform*d)
		g.append(grips[i] if a.xr else float(Input.is_key_pressed(KEY_Q if i==0 else KEY_E)))
		if a.xr and tracked[i] and (v.land or page!=""):
			a.hands[i].visible=true
			a.hands[i].position=d
			a.hands[i].basis=a.input_hand(i).basis
			a.tracking66.ports[i].draw(a.hands[i],true)
		elif a.xr and not tracked[i]: a.hands[i].hide()
	return [h,g]
func mini_tick(a,dt,tracked):
	if not ui: return
	var can=not a.blocked and a.xr_focused and (a.panel=="" or v.land!=null) and page==""
	var raised=tracked[0] and a.hands[0].global_position.y>a.cam.global_position.y-.36 if a.xr else Input.is_key_pressed(KEY_M)
	var use=a.setting("wrist_map") and ((mode==2 and not a.hunt and not a.spatial_active()) or (mode==1 and raised and (v.land or (not a.city and not a.hunt))))
	if not can or not use:
		mini.surface.hide()
		return
	if mode==1 and a.xr:
		var p=a.cam.to_local(a.hands[0].global_position)
		mini.surface.position=Vector3(clampf(p.x,-.4,.4),clampf(p.y+.14,-.24,.23),minf(-.51,p.z))
	else: mini.surface.position=Vector3(.34,-.16,-.78)
	if delay<=0 or not mini.surface.visible:
		redraw_map(a,mini)
		mini.update_screen()
func control(a,dt,axis,motion,accept,back_button,grips,valid):
	if not ui and (int(a.journal.data.get("radar80",1))==2 or net.online): mount(a)
	var click=a.xr and valid[0] and a.input_hand(0).is_button_pressed("primary_click")
	if click:
		hold+=dt
		if hold>=.46 and hold-dt<.46:
			if page!="": close(a)
			else: open(a)
	else: hold=0.
	if not ui: return false
	english=a.english
	delay-=dt
	if a.city and not a.hunt:
		var k=Coast.district(a.city.pos)
		if a.city.pos.distance_to(Coast.SPOTS[k])<32: a.journal.mark("ward80_"+str(k))
	var raw=world_input(a,grips,valid)
	var h=raw[0]
	var g=raw[1]
	var bits=int(g[0]>.55 and valid[0])+2*int(g[1]>.55 and valid[1])+4*int(accept if a.xr else Input.is_key_pressed(KEY_SPACE))
	if v.train and a.xr: bits=v.train.gesture(v.train.phase,bits,h,valid)
	if net.online or v.game: net.input(a,bits if page=="" else 0,h,position(a),g,valid,v.kind==11 and v.active)
	if page!="":
		hud.hide()
		mini.surface.hide()
		a.hud.hide()
		if a.xr:
			if not accept and not back_button: gate=false
			if not gate and back_button: gate=true; back(a); return true
			ui.pointer=Vector2(-1,-1)
			if valid[1] and not ui.map and not ui.photo:
				var hand=a.input_hand(1)
				var d=a.cam.global_basis.inverse()*a.rig.global_basis*hand.basis*Vector3.FORWARD
				var origin=a.cam.to_local(h[1])
				if d.z<-.3:
					var pt=origin+d*((ui.surface.position.z-origin.z)/d.z)
					var pixel=Vector2(320,412)+Vector2(pt.x,-pt.y)*1000/ui.surface.scale.x
					var idx=ui.index_at(pixel)
					if idx>=0 and idx<rows.size() and axis.length()<.22:
						ui.pointer=pixel
						cur=idx
			if not gate and accept: gate=true; choose(a); return true
			if ui.map and valid[0] and valid[1] and bits&3==3:
				var span=h[0].distance_to(h[1])
				if dist>.1: zoom=clampf(zoom*span/dist,.7,6.)
				dist=span
			else: dist=0.
			if not stick and axis.length()>.68:
				stick=true
				var jump=3 if page=="home" else 2
				var step=signi(int(axis.x*100)) if absf(axis.x)>absf(axis.y) else (-jump if axis.y>0 else jump)
				cur=posmod(cur+step,rows.size())
				temp=""
				refresh(a)
		if axis.length()<.33: stick=false
		if delay<=0:
			delay=.13
			refresh(a)
		return true
	if not accept and not back_button: gate=false
	if v.land:
		if a.xr and not gate and back_button: open(a,"root"); return true
		if not stick and absf(axis.x)>.7:
			v.yaw-=signf(axis.x)*a.snap_angle()
			stick=true
		if axis.length()<.3: stick=false
		a.hud.hide()
		a.crew.hide_body()
		if a.xr:
			a.crew.local_pose(a.rig,a.cam,a.hands,valid,a.offset,dt,false,false,a.tracking66.body_enabled and a.tracking66.allowed,a.tracking66)
			a.shade_motion(a.setting("shade_edges") and motion.length()>.18)
	if v.land or (a.city and not a.hunt and a.panel=="") or v.delay>0:
		if v.in_city() and is_instance_valid(v.marker): v.marker.visible=not a.hunt
		if v.in_city() and (a.hunt or a.panel!=""): pass
		else: v.tick(a,dt,motion,0 if gate else bits,h,g,valid,net)
	mini_tick(a,dt,valid)
	if delay<=0:
		delay=.125
		var raid101=v.kind==7 and v.active and v.heist101!=null
		hud.position.y=.146 if raid101 else (.225 if v.in_city() else -.224)
		var value=localize(v.msg if v.delay>0 else v.desc)
		if v.land and v.at_sea() and not v.active: value+="   /   "+localize(C.EVENTS[v.event])
		if gps!=null and not v.active:
			var rel=a.cam.global_basis.inverse()*(gps-position(a))
			var arrow=("→" if rel.x>0 else "←") if absf(rel.x)>absf(rel.z) else ("↑" if rel.z<0 else "↓")
			value="GPS   "+arrow+"  %d m"%position(a).distance_to(gps)
			if position(a).distance_to(gps)<3: gps=null
		var readable101=raid101 or (v.land!=null and (v.train!=null or v.story96!=null or (v.kind==2 and v.active)))
		if readable101: caption(a,value)
		else:
			if hud.has_meta("last_caption"):
				hud.remove_meta("last_caption")
				hud.font_size=38
				hud.pixel_size=.00061
			hud.text=value
		caption_back.visible=readable101 and not hud.text.is_empty()
		hud.visible=hud.text!="" and (v.land!=null or a.panel=="") and not (v.operation and v.active and a.hud.visible and v.delay<=0.)
	return v.land!=null
