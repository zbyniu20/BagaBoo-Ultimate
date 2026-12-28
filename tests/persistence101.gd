extends SceneTree
# Only used by persistence101.py with an isolated data directory.
const J=preload("res://scripts/journal.gd")
func _initialize():
	var args=OS.get_cmdline_user_args()
	if OS.get_environment("BBU_KILL_TEST")!="isolated" or args.size()!=2: quit(2);return
	var j=J.new(args[1])
	match args[0]:
		"seed":
			j.data.garage=[63,4,5,1210,7,2]
			if not j.mark("level0") or not j.mark("lock6") or not j.save(): quit(3);return
		"write":
			j.data.padding="x".repeat(2200000)
			for i in 12:
				j.data.generation=i
				if not j.save(): quit(4);return
			quit(5);return
		"check":
			if j.failed or j.damaged or not j.has("lock6") or not j.has("level0") or j.data.garage[3]!=1210: quit(6);return
			print("recovery ",j.restored_from," generation ",j.data.get("generation",-1))
			j.data.erase("padding")
			if not j.save(): quit(7);return
		"broken":
			if j.fresh or not j.damaged or j.save(): quit(8);return
		_: quit(9);return
	quit(0)
