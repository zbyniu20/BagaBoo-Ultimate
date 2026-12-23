extends Node3D
var labels := []
var palette := ["37eed1","fff0cf","ffbf57","e7e8ee","a5d9ec"]
var board := Node3D.new()
var gauge := []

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

func show_text(lines: Array, panel: bool):
	board.visible = panel
	if panel:
		for i in gauge.size():
			gauge[i].scale.y = 1+absf(sin(.8*i+Time.get_ticks_msec()*.002))*2
	for i in 5:
		var label: Label3D = labels[i]
		var value: String = lines[i]
		if label.get_meta("original","")!=value or label.get_meta("panel",false)!=panel:
			label.set_meta("original",value)
			label.set_meta("panel",panel)
			fit(label,value,i==3 and panel)
		if panel:
			label.position.y = [.54,.31,.112,-.205,-.60][i]
		else:
			label.position.y = [.71,.57,.417,-.44,-.59][i]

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
	label.pixel_size=minf(.00158,SAFE_WIDTH/width)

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
