extends "arrival101.gd"
# Keep the original tracking fixture and its premature right grip. Add two
# wrong actions at the very first HUD arrow and measure the first cue change.
var elapsed=0.
var looking=false
var initial=""
var first=-1.
func step(duration:float):
	if is_equal_approx(duration,8.7):
		elapsed=0.
		first=-1.
		looking=true
		initial=read_row(2)
		for hand in [0,1]:
			trackers[hand].set_input("grip",.94)
			super(.20)
			neutral()
			super(.20)
			elapsed+=.40
			check(read_row(2).begins_with("L ↑"),"wrong hand action must not move player")
	super(duration)
	elapsed+=duration
	if looking and not read_row(2).begins_with("L ↑") and not read_row(2).is_empty():
		first=elapsed
		looking=false
		print("INTRO115 ",hz," seconds to next instruction ",first," ",initial," => ",read_row(2))
func run():
	for rate in [72,90]:
		hz=rate
		await trial()
		check(first>0 and first<=60,"first successful input")
	print("Intro115 ",passed,"/",passed+failed)
	quit(int(failed>0))
