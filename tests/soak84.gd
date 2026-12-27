extends SceneTree
# Accelerated relay soak. No socket or audio driver in the timed loop.
class Sink extends "res://itch/room.gd":
	var count84=0
	var bytes84=0
	var errors84=0
	var delivered84={}
	var peak84=0
	func send_wire(id,bytes,reliable=true):
		if reliable or id==1 or bytes.size()>1100 or bytes[0]!=BUNDLE84: errors84+=1
		peak84=maxi(peak84,bytes.size())
		count84+=1
		bytes84+=bytes.size()
		delivered84[id]=delivered84.get(id,0)+1
		# Inspect a sample of each destination. Independent byte and packet
		# totals below also cover the packets not decoded for inspection.
		if delivered84[id]%101==1:
			var pos=1
			while pos<bytes.size():
				var n=bytes.decode_u16(pos)
				pos+=2
				if n!=330 or bytes[pos]!=21 or bytes[pos+1]==seats[id] or bytes.decode_u32(pos+2)!=generation: errors84+=1
				pos+=n
			if pos!=bytes.size(): errors84+=1
		return true
func _initialize(): call_deferred("run")
func run():
	var d=Sink.new()
	d.self_id=1
	d.server=true
	d.open=true
	d.ready=true
	d.generation=42
	var audio=preload("res://itch/speech83.gd").new()
	root.add_child(audio)
	audio.direct=d
	d.speech=audio
	audio.prompted=true
	var frame=PackedByteArray()
	frame.resize(330)
	frame[0]=21
	frame.encode_u32(2,d.generation)
	for i in range(1,31):
		d.seats[i]=i
		d.members[i]=true
		if i!=1: d.handle(i,PackedByteArray([22,1]),1)
	var expected=0
	var valid=0
	var drops=0
	var duplicates=0
	var size0=0
	var start=Time.get_ticks_msec()
	for k in 180000:
		var t=1000+k*20
		audio.tick(t)
		if k==3000: size0=OS.get_static_memory_usage()
		# Replace one talker every five seconds, allowing the voice hangover.
		var first=int(k/250)
		for j in 6:
			if j==5 and k>=250 and k%250<15: continue
			var i=2+(first+j)%29
			if (k*11+i)%37==0:
				drops+=1
				continue
			frame[1]=i
			frame.encode_u32(6,k+1)
			d.handle(i,frame,t)
			valid+=1
			expected+=28*332
			if (k+i)%71==0:
				duplicates+=1
				d.handle(i,frame,t)
		d.flush84()
		if audio.active.size()>6 or audio.last.size()>29 or not d.bundles.is_empty(): d.errors84+=1
		if k%30000==29999: print("relay seconds ",(k+1)/50," bytes ",d.bytes84," memory slope ",OS.get_static_memory_usage()-size0)
	var ok=d.errors84==0 and d.delivered84.size()==29 and d.bytes84-d.count84==expected and d.peak84<=1100
	print("SOAK84 ",ok," seconds=3600 seats=30 input=",valid," skipped_input=",drops," repeats=",duplicates," packets=",d.count84," bytes=",d.bytes84," peak=",d.peak84," errors=",d.errors84," ms=",Time.get_ticks_msec()-start)
	d.close()
	audio.free()
	quit(0 if ok else 1)
