extends SceneTree
# Isolated test project only. This test never contacts an account service.
class Demo extends "res://itch/account.gd":
	func post(_path,_body,_token): return true
var n=0
var bad=0
func check(ok):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL identity ",n)
func _initialize():
	var a=Demo.new()
	var room=preload("res://itch/room.gd").new()
	var fixture=preload("res://fixture.gd")
	check(a.begin("Pilot_59","fixture-82"))
	a.finish(0,200,[],JSON.stringify({"token":"test-only"}).to_utf8_buffer(),a.epoch)
	check(a.nonce.length()==32 and not a.nick)
	a.nonce=fixture.NONCE
	a.finish(0,200,[],JSON.stringify({"proof":fixture.LOGIN}).to_utf8_buffer(),a.epoch)
	check(a.nick=="Pilot_59" and a.expires>Time.get_ticks_msec())
	room.server=true
	room.ready=true
	room.seats[42]=2
	room.members[2]=true
	room.challenges[2]=fixture.NONCE
	var frame=PackedByteArray([room.TICKET])
	frame.append_array(fixture.LOGIN.to_ascii_buffer())
	room.handle(42,frame,5000)
	check(room.names.is_empty())
	frame=PackedByteArray([room.TICKET])
	frame.append_array(fixture.ROOM.to_ascii_buffer())
	room.handle(42,frame,10000)
	check(room.names.get(2)=="Pilot_59" and not room.challenges.has(2))
	room.display_name(2,"")
	room.handle(42,frame,15000)
	check(not room.names.has(2))
	room.challenges[2]="00000000000000000000000000000000"
	room.handle(42,frame,20000)
	check(not room.names.has(2))
	a.logout()
	check(not a.session_token and not a.nick)
	a.free()
	print("IDENTITY82 ",n-bad,"/",n)
	quit(int(bad>0))
