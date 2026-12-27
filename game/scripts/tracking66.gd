extends RefCounted
const Optical=preload("res://scripts/optical66.gd")
const BODY="com.oculus.permission.BODY_TRACKING"
const Lang=preload("res://scripts/locale_book.gd")
const CAPTION="Body tracking|Śledzenie ciała|Körpertracking|Seguimiento corporal|Suivi du corps|Lichaamstracking|Tracciamento corpo|Rastreamento corporal"
const HANDS="Hand tracking|Śledzenie dłoni|Handtracking|Seguimiento de manos|Suivi des mains|Handtracking|Tracciamento mani|Rastreamento das mãos"
const PERMIT="A • Allow body tracking in Quest|A • Zezwól na śledzenie ciała w Quest|A • Körpertracking in Quest erlauben|A • Permitir seguimiento en Quest|A • Autoriser le suivi sur Quest|A • Sta tracking toe op Quest|A • Consenti su Quest|A • Permitir no Quest"
const HELP="Thumb + index • A    Middle • B    Ring + drag • stick|Kciuk i wskazujący • A    Środkowy • B    Przesuń z serdecznym • gałka|Daumen + Zeigefinger • A    Mittel • B    Ring + ziehen • Stick|Pulgar + índice • A    Medio • B    Anular + mover • palanca|Pouce + index • A    Majeur • B    Annulaire + glisser • stick|Duim + wijsvinger • A    Middel • B    Ring + slepen • stick|Pollice + indice • A    Medio • B    Anulare + muovi • leva|Polegar + indicador • A    Médio • B    Anelar + mover • analógico"
const START="Right thumb + index • A|Prawy kciuk i wskazujący • A|Rechts Daumen + Zeigefinger • A|Pulgar e índice derechos • A|Pouce et index droits • A|Rechterduim en wijsvinger • A|Pollice e indice destri • A|Polegar e indicador direitos • A"
var ports:=[Optical.new(0),Optical.new(1)]
var allowed:=false
var body_enabled:=false
var hands_enabled:=true
var previous:=[0,0]
var body_status:="IK"
var refresh:=0.

func text(s:String)->String: return s.split("|")[Lang.index]

func reset():
	for h in ports: h.clear()
	previous.fill(0)
	refresh=0.

func settings(journal):
	hands_enabled=journal.data.get("hands66",true)==true
	body_enabled=journal.data.get("body66",false)==true
	allowed=not OS.has_feature("android") or BODY in OS.get_granted_permissions()

func toggle(a,body:bool):
	if not body and hands_enabled and a.xr and not a.sample_touch(a.controllers[1]):
		# Never disable the only input that can select this setting again.
		a.notice("Użyj prawego kontrolera Touch","Use the right Touch controller")
		return
	var before=a.journal.snapshot()
	if body:
		if OS.has_feature("android") and BODY not in OS.get_granted_permissions():
			a.journal.data.body66=true
			OS.request_permission(BODY)
		else: a.journal.data.body66=not body_enabled
	else: a.journal.data.hands66=not hands_enabled
	if not a.journal.commit(before): a.notice("Błąd zapisu","Save failed")
	settings(a.journal)
	reset()
	a.release_hands()
	a.left_safe=false
	a.right_safe=false

func current(a,i:int):
	return ports[i] if ports[i].control else a.controllers[i]

func sample(a,dt:float,tracked:Array):
	refresh-=dt
	if refresh<=0.:
		refresh=1.
		if OS.has_feature("android") and body_enabled: allowed=BODY in OS.get_granted_permissions()
	var switched:=false
	for i in 2:
		var h=ports[i]
		var touch:bool=a.sample_touch(a.controllers[i])
		if hands_enabled and not touch:
			h.refresh_source(dt)
			h.control=h.read(h.tracker,a.cam.transform,a.rig.global_transform,dt,touch)
		elif h.optical or h.control: h.clear()
		var mode:=1 if touch else (2 if h.control else 0)
		if previous[i]!=mode:
			if previous[i]!=0:
				switched=true
				if i==0: a.left_safe=false
				else: a.right_safe=false
			previous[i]=mode
		tracked[i]=touch or (h.control and h.ready)
	if switched:
		a.release_hands()
		a.pad_pressed=[true,true]
		if a.city: a.city.speed=0

func status(a)->String:
	var values:PackedStringArray=[]
	for i in 2:
		var h=ports[i]
		values.append(str(h.count)+"/26" if h.control else ("Touch" if a.xr and a.sample_touch(a.controllers[i]) else "–"))
	return "L  "+values[0]+"     R  "+values[1]+"     •     "+body_status
