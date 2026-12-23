extends SceneTree

# Check the actual resource (including the imported .res in Android exports).
func _initialize():
	var action_map=load("res://openxr_action_map.tres")
	if not action_map:
		quit(2)
		return
	var touch:={}
	for profile in action_map.interaction_profiles:
		if profile.interaction_profile_path!="/interaction_profiles/oculus/touch_controller": continue
		for binding in profile.bindings:
			var key:String=binding.action.resource_name
			if not touch.has(key): touch[key]=[]
			touch[key].append(binding.binding_path)
	var count:=0
	var errors:=0
	for hand in ["left","right"]:
		var prefix:String="/user/hand/"+hand+"/"
		var expected:={
			"grip_pose":"input/grip/pose",
			"primary":"input/thumbstick",
			"grip":"input/squeeze/value",
			"haptic":"output/haptic",
			"ax_button":"input/x/click" if hand=="left" else "input/a/click",
			"by_button":"input/y/click" if hand=="left" else "input/b/click"}
		for key in expected:
			count+=1
			if not (prefix+expected[key]) in touch.get(key,[]):
				printerr("FAIL Touch ",key," ",hand)
				errors+=1
	print("Touch bindings ",count-errors,"/",count)
	quit(int(errors>0))
