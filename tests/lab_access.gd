extends "res://scripts/access.gd"
# Loaded only by external desktop test runners.
func _init():
	category="ADULT"
func social()->bool:
	return not suspended and category=="ADULT"
