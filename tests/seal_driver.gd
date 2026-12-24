extends RefCounted
# Test fixtures position the walker. Uses the caller's actual A button path.
static func solve(q,press:Callable,wait_frames:Callable):
	match q.style:
		0:
			for i in 2:
				q.pos=q.socket27()
				press.call()
		1:
			q.pos=q.LIFT
			press.call()
			q.pos=q.DIAL+Vector3.RIGHT*.85
			for i in 8: press.call()
			q.pos=q.LIFT+Vector3.UP*4
			press.call()
		2,4:
			q.pos=q.STAMP
			for i in 850:
				if q.ready27(): break
				if q.beat27() and (not q.imprint or int(q.clock/2.4)>int(q.sampled/2.4)): press.call()
				else: wait_frames.call()
		3:
			q.pos=q.socket27()
			for i in 80: wait_frames.call()
		5:
			q.pos=q.STAMP
			press.call()
			q.pos=q.socket27()
			press.call()
	q.pos=q.STAMP
