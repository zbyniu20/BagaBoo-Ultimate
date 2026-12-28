extends "intro115.gd"
func run():
	seed(119)
	for i in 10:
		for rate in [72,90]:
			hz=rate
			await trial()
			check(first>0 and first<=60,"first action")
	print("STARTS119 ",passed,"/",passed+failed)
	quit(int(failed>0))
