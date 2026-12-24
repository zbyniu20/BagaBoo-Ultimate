extends RefCounted

# A course contains only fixed-width cell heights and three marker indices.
const BYTES:=106
const DEFAULT:=[350,10,349]
const DIMS:=[Vector2i.ONE,Vector2i(2,1),Vector2i(1,3),Vector2i(2,2)]
const Lang=preload("res://scripts/locale_book.gd")
const TEXT:=[
	["Edytor trasy","Course editor"],["Pędzel","Brush"],["Ustaw start","Set start"],["Ustaw bramę","Set gate"],
	["Ustaw metę","Set finish"],["Miejsce","Slot"],["Zapisz","Save"],["Wczytaj","Load"],["Zastąpić?","Replace?"],
	["Wróć","Back"],["Wyceluj w wolne pole","Aim at a free tile"],["Sprawdź przejazd i znaczniki","Check course and markers"],
	["Zapisano","Saved"],["Puste lub uszkodzone","Empty or damaged"],["Błąd zapisu","Save failed"],
	["Graj od startu","Race from start"],["Pauza → Edytor trasy","Pause → Course editor"]]
static func t(i:int)->String: return TEXT[i][int(Lang.index!=1)]
var marks:=DEFAULT.duplicate()
var slot:=0
var brush:=0
var pending:=""
var signs:=[]
var racing:=false

static func cell(n:int)->Vector3: return Vector3(n%20-9.5,0,n/20-17.5)
static func grid(n:int)->Vector2i: return Vector2i(n%20,n/20)

static func encode(tiles:Dictionary,gates:Array)->PackedByteArray:
	var empty:=PackedByteArray()
	if tiles.size()>80 or gates.size()!=3: return empty
	var data:=PackedByteArray()
	data.resize(BYTES)
	var graph:=AStarGrid2D.new()
	graph.region=Rect2i(0,0,20,20)
	graph.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	graph.update()
	for key in tiles:
		if typeof(key)!=TYPE_INT or key<0 or key>=400 or cell(key).length()<1.6: return empty
		var h=tiles[key]
		if typeof(h)!=TYPE_INT or h<1 or h>3: return empty
		data[key/4]|=h<<((key%4)*2)
		graph.set_point_solid(grid(key))
	for k in 3:
		var n=gates[k]
		if typeof(n)!=TYPE_INT or n<0 or n>=400 or gates.count(n)>1 or tiles.has(n): return empty
		if graph.get_id_path(grid(350 if k==0 else gates[k-1]),grid(n)).is_empty(): return empty
		data.encode_u16(100+2*k,n)
	return data

static func decode(data:PackedByteArray)->Dictionary:
	if data.size()!=BYTES: return {}
	var tiles:={}
	var gates:=[]
	for i in 400:
		var h:=(data[i/4]>>((i%4)*2))&3
		if h: tiles[i]=h
	for i in 3: gates.append(data.decode_u16(100+i*2))
	if encode(tiles,gates)!=data: return {}
	return {"tiles":tiles,"marks":gates}

static func host_slot(j)->int:
	var n=j.data.get("host_course29",0)
	return int(n) if typeof(n) in [TYPE_INT,TYPE_FLOAT] and n>=0 and n<=2 and n==int(n) else 0

static func read_slot(j,index:int)->PackedByteArray:
	var value=j.data.get("course29_"+str(index),"")
	if not value is String or value.length()!=2*BYTES or value.begins_with("-") or value.begins_with("+") or not value.is_valid_hex_number(false): return PackedByteArray()
	var raw:PackedByteArray=value.hex_decode()
	return raw if not decode(raw).is_empty() else PackedByteArray()

func setup(w,j):
	var active=j.data.get("gates29",[])
	if active is Array and active.size()==3:
		var valid:=[]
		for n in active:
			if typeof(n) in [TYPE_INT,TYPE_FLOAT] and n>=0 and n<400 and n==int(n) and not valid.has(int(n)): valid.append(int(n))
		if valid.size()==3: marks=valid
	for k in 3:
		var sign=w.ink.shape(w,cell(marks[k])+Vector3.UP*.04,Vector3(.88,.04,.88),["37eed1","ffbf57","ed59c6"][k],"pole")
		signs.append(sign)
		var label:=Label3D.new()
		w.add_child(label)
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.text=["S","◆","F"][k]
		label.font_size=82
		label.position=sign.position+Vector3.UP*.43
		sign.set_meta("label",label)

func redraw():
	for i in signs.size():
		signs[i].position=cell(marks[i])+Vector3.UP*.04
		signs[i].get_meta("label").position=signs[i].position+Vector3.UP*.43

func rows(j):
	var d:Vector2i=DIMS[brush]
	if pending!="": return [t(9),t(8)]
	return [t(1)+"  %d × %d"%[d.x,d.y],t(2)+"  S",t(3)+"  ◆",t(4)+"  F",t(5)+"  %d/3  "%(slot+1)+("○" if read_slot(j,slot).is_empty() else "●"),t(6),t(7),t(15),t(9)]

func select(app,i:int):
	var h=app.hunt
	var j=app.journal
	var key:="course29_"+str(slot)
	var action:=pending
	pending=""
	if action!="":
		if i==0:
			app.go("course",5)
			return
		i=5 if action=="save" else 6
	if i==0:
		brush=(brush+1)%DIMS.size()
		app.go("")
	elif i in [1,2,3]:
		if h.focus<0 or h.tiles.has(h.focus) or h.focus in marks:
			app.notice(t(10),t(10))
			return
		var before=j.snapshot()
		j.data.gates29=marks.duplicate()
		j.data.gates29[i-1]=h.focus
		if j.commit(before):
			marks=j.data.gates29.duplicate()
			redraw()
			app.go("")
		else: app.notice(t(14),t(14))
	elif i==4:
		slot=(slot+1)%3
		app.go("course",i)
	elif i==5:
		var raw:=encode(h.tiles,marks)
		if raw.is_empty(): app.notice(t(11),t(11))
		elif action=="" and j.data.has(key):
			pending="save"
			app.go("course")
		else:
			var before=j.snapshot()
			j.data[key]=raw.hex_encode()
			j.data.host_course29=slot
			var msg:=t(12 if j.commit(before) else 14)
			app.go("course",i)
			app.notice(msg,msg)
	elif i==6:
		var data:=decode(read_slot(j,slot))
		if data.is_empty(): app.notice(t(13),t(13))
		elif action=="":
			pending="load"
			app.go("course")
		else:
			var before=j.snapshot()
			j.data.blocks=data.tiles.duplicate()
			j.data.gates29=data.marks.duplicate()
			j.data.host_course29=slot
			if not j.commit(before):
				app.notice(t(14),t(14))
				return
			h.history.clear()
			h.apply_blocks(app.world,data.tiles,h.revision+1)
			h.pos=Vector3.ZERO
			marks=data.marks
			redraw()
			app.go("")
	elif i==7:
		if encode(h.tiles,marks).is_empty(): app.notice(t(11),t(11))
		else:
			h.pos=cell(marks[0])
			h.trial=true
			h.lap=0.
			h.split=false
			racing=true
			h.finish22=cell(marks[1])
			app.go("")
	else: app.go("break",8)

func stamp(h)->Dictionary:
	var data:Dictionary=h.tiles.duplicate()
	var d:Vector2i=DIMS[brush]
	var level:int=(data.get(h.focus,0)+1)%4
	for row in d.y:
		for col in d.x:
			var n:int=h.focus+row*20+col
			if n>=400 or h.focus%20+col>=20: return {}
			if not level: data.erase(n)
			elif n in marks or cell(n).length()<1.6 or cell(n).distance_to(h.pos)<.86: return {}
			else: data[n]=level
	return {"tiles":data} if data.size()<=80 else {}
