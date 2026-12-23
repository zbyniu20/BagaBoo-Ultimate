extends SceneTree
const Arcade = preload("res://scripts/arcade.gd")
var good := 0
var bad := 0

func _initialize():
	for id in 16:
		for seed_value in [5,99,303]:
			play(id,seed_value)
		var idle := Arcade.new(id,1)
		for i in 62: idle.tick(1)
		if not idle.closed or idle.victory: bad+=1
		else: good+=1
	print("Arcade ",good,"/",good+bad)
	quit(1 if bad else 0)

func play(id: int, n: int):
	var g := Arcade.new(id,n)
	preload("arcade_driver.gd").play(id,g)
	if not g.victory:
		printerr("FAIL arcade ",id," ",n," ",g.hits)
		bad+=1
	else: good+=1
