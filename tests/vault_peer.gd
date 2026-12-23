extends "city_peer.gd"
# Scripted route samples, real menu actions, room transport, state and journal.
var alarm_seen:=false
var progress_seen:=false
var arrived:=false
var route:Array=[]
func _process(dt):
	OS.delay_msec(8)
	if not app or exiting: return false
	var room=app.room
	if Time.get_ticks_msec()-initial>57000:
		print("timeout vault ",stage," ",app.panel," ",app.city.pos if app.city else null," ",app.city.seals if app.city else -1)
		quit(2)
		return false
	match stage:
		1:
			if room.count==2:
				app.parent_menu()
				choose(1)
				choose(6)
				stage=2
		2:
			if app.panel=="key" and not app.puzzle.waiting:
				choose(int(app.puzzle.answer[app.puzzle.step])-1)
			elif app.panel=="contract":
				choose(0)
				stage=3
		3:
			if app.panel=="" and app.city.mode==1 and app.crew.actors.size()==1:
				app.parent_menu()
				choose(9)
				choose(7)
				stage=4
		4:
			if app.city.job==7:
				route=[Vector3(-48,0,0),Vector3(-48,0,-24)] if room.guest==1 else [Vector3(0,0,-84)]
				stage=5
		5:
			var c=app.city
			progress_seen=progress_seen or c.hold>0
			alarm_seen=alarm_seen or c.chasing
			if c.seals==3 and not arrived:
				route=[Vector3(48,0,-24)] if room.guest==1 else [Vector3.ZERO]
				arrived=true
			if not route.is_empty():
				c.pos=c.pos.move_toward(route[0],minf(dt,.10)*7.9)
				if c.pos==route[0]: route.pop_front()
			if c.job==0:
				if c.coins!=900 or not progress_seen or not alarm_seen or not app.journal.has("fog_vault"):
					print("timeout unexpected reward ",c.coins," hold ",progress_seen," alarm ",alarm_seen," loss ",c.loss)
					quit(3)
					return false
				print("synced vault ",room.guest," coins ",c.coins)
				exiting=true
				call_deferred("finish")
	return false
