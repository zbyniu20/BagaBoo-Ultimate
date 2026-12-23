extends "res://scripts/director.gd"
# Private screen. This label is never stored in the save, HUD cache, metrics or logs.
const TextID=preload("labels.gd")
var diagnostic
var id_label:Label3D
var number_id:=0
var active_id:=false
var deadline_id:=0
var status_id:=0
var next_id:=0

func _ready():
	super._ready()
	if Engine.has_singleton("BagaProbe"): diagnostic=Engine.get_singleton("BagaProbe")

func network_choices()->Array:
	return [TextID.word(2 if active_id else 0,Lang.index)+" • Meta ID",TextID.word(2,Lang.index)]

func hint_ab()->String:
	return TextID.word(status_id,Lang.index)+" • 20 s"

func clear_id():
	if is_instance_valid(id_label):
		id_label.text=""
		id_label.hide()
		id_label.queue_free()
	id_label=null
	if active_id and diagnostic: diagnostic.hide_id()
	active_id=false
	status_id=0

func go(menu:String,at:=0):
	if menu!="network" and active_id: clear_id()
	super.go(menu,at)

func select():
	if panel!="network":
		super.select()
		return
	if cursor or active_id:
		clear_id()
		go("top",2)
		return
	number_id+=1
	var allowed=diagnostic and not room.access.suspended and room.access.category not in ["CHILD","TEEN","EARLY_TEEN","LATE_TEEN"] and zone==-1
	if not allowed or not diagnostic.show_id(number_id):
		status_id=1
		redraw()
		return
	active_id=true
	status_id=20
	next_id=0
	deadline_id=Time.get_ticks_msec()+10000
	redraw()

func refresh_id(t:int):
	if not active_id: return
	if panel!="network" or t>=deadline_id or room.access.suspended or room.access.category not in ["UNKNOWN","ADULT"]:
		clear_id()
		redraw()
		return
	if t<next_id: return
	next_id=t+100
	var value:String=diagnostic.poll_id(number_id)
	if value=="pending": return
	if value.is_empty() or value.length()>20 or value[0]=="0" or value.strip_edges()!=value:
		clear_id()
		status_id=1
		redraw()
		return
	for c in value:
		if c not in "0123456789":
			clear_id()
			status_id=1
			redraw()
			return
	if value.length()==20 and value>"18446744073709551615":
		clear_id()
		status_id=1
		redraw()
		return
	if is_instance_valid(id_label):
		if id_label.text!=value: clear_id()
		return
	deadline_id=t+20000
	status_id=2
	id_label=Label3D.new()
	id_label.font_size=42
	id_label.pixel_size=.00115
	id_label.no_depth_test=true
	id_label.position=Vector3(0,.35,-1.25)
	cam.add_child(id_label)
	id_label.text=value
	redraw()

func _physics_process(dt:float):
	super._physics_process(dt)
	refresh_id(Time.get_ticks_msec())

func end_session():
	clear_id()
	super.end_session()

func _exit_tree():
	clear_id()
