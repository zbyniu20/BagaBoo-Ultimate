extends Node3D
var labels := []
var palette := ["37eed1","fff0cf","ffbf57","e7e8ee","a5d9ec"]
var board := Node3D.new()
var gauge := []
var strips:=[]
var gentle:=false

func plate(x: float, y: float, w: float, h: float, color: String, depth: float):
	var tile := BoxMesh.new()
	tile.size = Vector3(w,h,.004)
	var part := MeshInstance3D.new()
	part.mesh = tile
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(color)
	mat.no_depth_test = true
	mat.render_priority = 1+int(depth*100)
	part.material_override = mat
	board.add_child(part)
	part.position = Vector3(x,y,-1.85+depth)
	return part

func _ready():
	add_child(board)
	plate(0,0,2.38,1.42,"111521",0)
	plate(0,.554,2.38,.21,"1c2736",.01)
	plate(0,-.55,2.38,.006,"31485c",.01)
	plate(0,.708,2.38,.012,"b45b34",.01)
	for x in [-1,1]:
		for y in [-1,1]:
			plate(x*1.155,y*.643,.013,.089,"ce9057",.012)
			plate(x*1.107,y*.687,.108,.009,"ce9057",.012)
	for x in [-1,1]:
		for i in 12:
			var bar = plate(x*(1.09-i*.032),.554,.014,.026,"39d5bc",.02)
			gauge.append(bar)
	for i in 5:
		var label := Label3D.new()
		add_child(label)
		label.font_size = [44,70,48,44,40][i]
		label.pixel_size = .00158
		label.outline_size = 8
		label.outline_modulate = Color("080914")
		label.no_depth_test = true
		label.render_priority = 8
		label.outline_render_priority = 7
		label.position.z = -1.79
		label.modulate = Color(palette[i])
		labels.append(label)
		var bar=plate(0,0,1,.115,"0b1322",.022)
		bar.reparent(self,false)
		bar.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		bar.material_override.albedo_color=Color("090f20ba")
		bar.hide()
		strips.append(bar)

var split:=false
func show_text(lines: Array, panel: bool,store:=false):
	if store!=split:
		split=store
		board.scale.x=.50 if split else 1.
		board.position.x=-.594 if split else 0.
		for tag in labels:
			tag.position.x=-.57 if split else 0.
			tag.remove_meta("original")
	board.visible = panel
	if panel:
		for i in gauge.size():
			gauge[i].scale.y = 1.+(i%4)*.43 if gentle else 1+absf(sin(.8*i+Time.get_ticks_msec()*.002))*2
	for i in 5:
		var label: Label3D = labels[i]
		var value: String = lines[i]
		if label.get_meta("original","")!=value or label.get_meta("panel",false)!=panel:
			label.set_meta("original",value)
			label.set_meta("panel",panel)
			fit(label,value,i==3 and panel)
			if i==0 and panel:
				var clear_edges:=not split and measure(label.text,label.font_size)*label.pixel_size<1.38
				for bar in gauge: bar.visible=clear_edges
			strips[i].visible=not panel and not value.strip_edges().is_empty()
			if strips[i].visible:
				var span:=0.
				var rows:=label.text.split("\n")
				for row in rows: span=maxf(span,measure(row,label.font_size))
				strips[i].scale.x=span*label.pixel_size+.105
				strips[i].scale.y=(label.font_size*label.pixel_size*1.15*rows.size()+.026)/.115
		if panel:
			label.position.y = [.54,.31,.112,-.205,-.60][i]
		else:
			label.position.y = [.777,.624,.472,-.52,-.65][i]
			strips[i].position.y=label.position.y

# Measure real glyph advances. Uppercase, accented text and narrow letters
# have very different widths. Split long paragraphs without breaking codes.
const SAFE_WIDTH:=2.17
func measure(text:String,size:int)->float:
	return ThemeDB.fallback_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func fit(label:Label3D,text:String,paragraph:bool):
	var rows:=text.split("\n")
	var size:=label.font_size
	if paragraph and rows.size()==1 and measure(text,size)>SAFE_WIDTH/.00158:
		var words:=text.split(" ",false)
		var best:=-1
		var distance:=text.length()
		var cursor:=0
		for i in range(1,words.size()):
			cursor+=words[i-1].length()+1
			var diff:=absi(text.length()-2*cursor)
			if diff<distance:
				distance=diff
				best=i
		if best>0:
			rows=PackedStringArray([" ".join(words.slice(0,best))," ".join(words.slice(best))])
	var width:=1.
	for row in rows: width=maxf(width,measure(row,size))
	label.text="\n".join(rows)
	label.pixel_size=minf(.00158,(1.02 if split else SAFE_WIDTH)/width)

# A compact destination board, updated only when focus or language changes.
var entries:=[]
var selected:=-1
var previous:=[]
func categories(items:Array,focus:int):
	if items.is_empty():
		if selected>=0:
			for tag in entries: tag.hide()
			selected=-1
		return
	if selected==focus and previous==items: return
	if entries.is_empty():
		for i in 6:
			var tag:=Label3D.new()
			tag.no_depth_test=true
			tag.render_priority=8
			tag.font_size=42
			tag.outline_size=5
			tag.position=Vector3((i%2-.5)*1.1,-.078-.167*(i/2),-1.785)
			add_child(tag)
			entries.append(tag)
	previous=items
	selected=focus
	for i in 6:
		var tag=entries[i]
		tag.show()
		tag.text=("◆  " if i==focus else "%02d  "%(i+1))+items[i]
		tag.modulate=Color("37eed1" if i==focus else "cedbeb")
		tag.pixel_size=minf(.00158,1.01/maxf(1.,measure(tag.text,42)))

var shade:MeshInstance3D
func edge_shade(moving:bool):
	if moving and not shade:
		shade=MeshInstance3D.new()
		shade.mesh=QuadMesh.new()
		shade.mesh.size=Vector2(3,3)
		shade.position.z=-.42
		var mat:=ShaderMaterial.new()
		mat.shader=preload("res://scripts/comfort.gdshader")
		mat.render_priority=-100
		shade.material_override=mat
		add_child(shade)
	if shade: shade.visible=moving
