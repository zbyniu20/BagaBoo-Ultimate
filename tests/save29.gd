extends "continuity.gd"

func break_copy(ext):
	var f=FileAccess.open(fn+ext,FileAccess.WRITE)
	f.store_string("{")
	f.close()

func run():
	boot()
	var j=app.journal
	app.enter(3)
	touch()
	touch()
	var track=preload("res://scripts/course.gd")
	var bytes=track.encode({21:2,22:1},[330,190,110])
	j.data.course29_2=bytes.hex_encode()
	j.data.host_course29=2
	j.data.training28=7
	j.data.locker28={"2-4":true}
	j.data.crest29_0=2
	j.data.marks.lock6=true
	for n in 3:
		j.data.marker=n
		check(j.save(),"rotate")
	for suffix in ["",".bak",".reserve"]:
		var readback=Journal.new(fn)
		check(readback.restored_from==suffix and not readback.damaged,"select "+suffix)
		check(readback.has("lock6") and readback.data.training28==7,"progress")
		check(track.host_slot(readback)==2,"host selection")
		check(readback.data.locker28["2-4"] and app.lab29.crest(readback)==2,"cosmetics")
		check(track.read_slot(readback,2)==bytes,"workshop")
		check(Book.valid(readback.data.checkpoint,3),"trail")
		break_copy(suffix)
	var damaged=Journal.new(fn)
	check(damaged.failed and damaged.damaged and not damaged.save(),"do not overwrite")
	check(FileAccess.get_file_as_string(fn)=="{","original retained")
	app.queue_free()
	await create_timer(.4).timeout
	for suffix in ["",".bak",".reserve",".reserve.tmp",".new",".cfg"]:
		if FileAccess.file_exists(fn+suffix): DirAccess.remove_absolute(fn+suffix)
	print("Save29 ",passed,"/",passed+failed)
	quit(int(failed>0))
