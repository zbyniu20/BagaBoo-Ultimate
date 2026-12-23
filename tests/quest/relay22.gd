extends SceneTree
# Original 40 cases plus packet loss, interruption and replay.
const Trip=preload("res://quest/convoy.gd")
const Car=preload("res://scripts/tide.gd")
var failures:=0
func check(ok,msg):
	if not ok:
		failures+=1
		printerr("FAIL ",msg)

func _initialize():
	for hz in [72,90]:
		for speed in [0.,3.,5.,8.,11.]:
			for lag in [0,100,250,450]:
				var a=Trip.new()
				var b=Trip.new()
				a.relay=true
				b.relay=true
				var h=Car.new()
				var c=Car.new()
				h.pos=Trip.ROUTE[0]
				c.speed=speed
				var cache:={}
				var queue:=[]
				var snapshot:={}
				for tick in hz*3:
					var t:=roundi(tick*1000./hz)
					c.pos=h.pos+Vector3.RIGHT*(0. if speed==0 else -4.7+speed*t*.001)
					if tick%roundi(hz/15.)==0:
						cache={"at":c.pos,"until":t+1250,"car":b.state(c),"sent":t}
						queue.push_back({"at":h.pos,"until":t+lag+1250,"car":a.state(h),"received":t+lag,"sent":t})
					a.checkpoint(h,cache,1./hz,t,true)
					while queue.size() and queue[0].received<=t: snapshot=queue.pop_front()
					if snapshot.size(): b.checkpoint(c,snapshot,1./hz,t,false)
				check(a.step==int(speed==0.) and a.step==b.step,[hz,speed,lag,a.step,b.step])
	print("Relay matrix ",40-failures,"/40")
	var h=Trip.new()
	var b=Trip.new()
	var c=Car.new()
	h.toggle(true)
	b.toggle(false)
	var now:=0
	var events:=0
	for run in 2:
		for i in 4:
			c.pos=Trip.ROUTE[i]
			for k in 28:
				now+=100
				if k==6:
					h.checkpoint(c,{},.1,now,true)
					continue
				var sample={"at":c.pos,"until":now+1000,"car":b.state(c),"sent":now}
				if k%4==0: continue
				events+=int(h.checkpoint(c,sample,.1,now,true))
				if k<16: check(h.step==i,"short stop")
				check(not h.checkpoint(c,sample,.1,now,true),"duplicate")
				sample.sent-=200
				check(not h.checkpoint(c,sample,.1,now,true),"out of order")
				if k>20 or h.step==i: b.checkpoint(c,{"at":c.pos,"until":now+1000,"car":h.state(c),"sent":now},.1,now,false)
			check(h.step==i+1 and b.step==i+1,"step")
		if run==0: h.toggle(true)
	check(events==8 and h.run_id==2 and b.run_id==2,"restart")
	print("Relay events ",events,"/8, failures ",failures)
	quit(int(failures>0))
