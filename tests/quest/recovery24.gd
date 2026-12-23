extends SceneTree
const Journal=preload("res://scripts/journal.gd")
const Shift=preload("res://quest/shift24.gd")
const Party=preload("res://quest/signal_party.gd")
const Tour=preload("res://quest/tour24.gd")
var checks:=0
var failed:=0
func check(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func damage(path):
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string("{")
	f.close()
func _initialize(): call_deferred("run")
func run():
	var fn="user://restore24-%d.json"%OS.get_process_id()
	var shift=Shift.new()
	var j=Journal.new(fn)
	j.mark("unlock")
	j.mark("second")
	j.mark("third")
	damage(fn)
	damage(fn+".bak")
	var restored=Journal.new(fn)
	check(restored.restored_from==".reserve" and restored.has("unlock"),"second backup")
	check(restored.save() and Journal.new(fn).has("unlock"),"restore")
	var p=Party.new()
	p.configure(1,3,2424,0)
	p.choose(3)
	p.marks=p.full()
	p.start(0)
	for step in [6,12,18]:
		p.beat=step
		shift.persist(p,restored)
		var fresh=Journal.new(fn)
		check(shift.stored(fresh)==[3,step],"on disk")
		var successor=Party.new()
		successor.configure(1,4,8484,2000)
		check(successor.choose(3,step) and successor.marks==0 and not successor.start(0),"new readiness")
		successor.marks=successor.full()
		check(successor.start(0) and successor.beat==step,"resume checkpoint")
	for invalid in [[],[4,17,1],[9,6,0],["id",12,0],[1,6,Time.get_unix_time_from_system()-3601]]:
		j.data.shift24=invalid
		check(shift.stored(j).is_empty(),"invalid")
	p.mode=Party.Mode.WON
	p.beat=24
	shift.persist(p,restored)
	check(shift.stored(Journal.new(fn)).is_empty(),"completion")
	check(shift.monitor(p,2100)==1,"interruption")
	check(shift.monitor(p,3200)==1 and shift.drops==1,"one interruption")
	p.last_seen={1:0,2:4200,3:4200}
	check(shift.monitor(p,4200)==2 and shift.recovered==1,"recovered")
	check(shift.monitor(p,35000)==-1,"timeout")
	var player=Party.new()
	player.configure(2,3,p.world,0)
	player.receive(1,p.state(0),0)
	var a=Tour.new()
	var b=Tour.new()
	a.toggle(p,true)
	b.toggle(player,false)
	check(not b.willing,"locked")
	var vote=b.packet(player,100)
	check(a.receive(p,2,vote,true) and not a.receive(p,2,vote,true),"no duplicates")
	check(not a.city,"incomplete crew")
	var board=a.packet(p,110)
	board[16]=7
	board[17]=1
	check(not b.receive(player,1,board,true) and not b.city,"no forced entry")
	b.toggle(player,true)
	check(not b.receive(player,3,board,true) and not b.receive(player,1,board,false),"owner and lock")
	check(b.receive(player,1,board,true) and b.city,"admission")
	var stale=board.duplicate()
	board.encode_u32(10,4)
	board.encode_u16(14,2)
	board[17]=0
	board[16]=0
	check(b.receive(player,1,board,true) and not b.city and not b.willing,"return")
	check(not b.receive(player,1,stale,true),"stale board")
	var stats=preload("res://scripts/flight_check.gd").new()
	stats.sample(.02)
	check(shift.export_summary(p,restored,stats,-1),"report")
	var report=JSON.parse_string(FileAccess.get_file_as_string("user://beta24.json"))
	check(report is Dictionary and report.players==3 and report.interruptions==1 and report.p95_ms==20 and not report.has("identity"),"report fields")
	for suffix in ["",".new",".bak",".reserve"]: damage(fn+suffix)
	var bad=Journal.new(fn)
	check(bad.damaged and not bad.save() and FileAccess.get_file_as_string(fn)=="{","corruption preserved")
	for suffix in ["",".new",".bak",".reserve"]: DirAccess.remove_absolute(fn+suffix)
	print("RECOVERY24 ",checks-failed,"/",checks)
	quit(int(failed>0))
