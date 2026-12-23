extends SceneTree
# Accelerated network clock. Every simulated second includes snapshots and actions.
const Party=preload("res://quest/signal_party.gd")
var failures:=0
var checks:=0
var t:=0
var rounds:=0
var sent:=0
func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<=6: printerr("FAIL ",label)
func _initialize(): call_deferred("run")
func sync_all(team):
	var frame=team[0].state(t)
	for player in team.slice(1):
		player.receive(1,frame,t)
		sent+=frame.size()
		check(player.mode==team[0].mode and player.job==team[0].job and player.beat==team[0].beat and player.marks==team[0].marks and player.scanned==team[0].scanned,"mismatch")
func act(team,p,v):
	check(p.submit(v,t),"action")
	if p.me>1:
		check(team[0].receive(p.me,p.request,t),"delivery")
		sent+=p.request.size()
		check(not team[0].receive(p.me,p.request,t),"duplicate")
func run():
	var start=Time.get_ticks_msec()
	var first_mem=OS.get_static_memory_usage()
	while t<10800000 and not failures:
		for n in range(2,7):
			var team=[]
			for i in n:
				var p=Party.new()
				p.configure(i+1,n,1+rounds,t)
				team.append(p)
			var host=team[0]
			for job in 5:
				var previous=host.state(t)
				var skip=6*(rounds%4)
				check(host.choose(job,skip),"job")
				check(not team[1].choose(0),"guest authority")
				sync_all(team)
				check(not team[1].receive(1,previous,t),"stale")
				for p in team: act(team,p,4)
				check(host.start(t),"start")
				sync_all(team)
				check(host.beat==skip,"checkpoint")
				var iterations=0
				while host.mode==Party.Mode.LIVE and iterations<320 and failures==0:
					iterations+=1
					t+=1000
					var beat=host.beat
					for p in team:
						check(p.hint(true)!="" and p.hint(false)!="","localized")
						if p.done(p.me): continue
						if not p.can_act(p.me):
							check(not p.submit(0,t),"turn")
							continue
						act(team,p,p.tone(p.me))
						if beat!=host.beat: break
					sync_all(team)
				check(host.mode==Party.Mode.WON and not host.strikes,"completion")
				rounds+=1
				if failures: break
			if failures: break
		if rounds%50==0: await process_frame
	print("SHIFT24 checks ",checks-failures,"/",checks," virtual_ms ",t," finished ",rounds," bytes ",sent," wall_ms ",Time.get_ticks_msec()-start," delta_bytes ",OS.get_static_memory_usage()-first_mem)
	quit(int(failures!=0))
