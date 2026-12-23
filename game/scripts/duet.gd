extends RefCounted

# One repeat every four beats. All times in seconds of unpaused play.
enum Phase { RECORD, REPLAY, BRIDGE, WON }
const BEAT := 0.75
const LOOP := 4 * BEAT
const UNFOLD := 0.9
const LEFT := Vector3(-0.49, 1.04, 0.5)
const RIGHT := Vector3(0.49, 1.04, -1.6)
const START := 2.4
const FINISH := -7.0
const EDGE := -2.55
var phase := Phase.RECORD
var z := START
var elapsed := 0.0
var bridge_time := 0.0
var misses := 0
var loops := 0
var first_clear := false

func reset() -> void:
	phase = Phase.RECORD
	z = START
	clear_tape()

func clear_tape() -> void:
	elapsed = 0.0
	bridge_time = 0.0
	misses = 0
	loops = 0
	first_clear = false

func cancel() -> void:
	if phase == Phase.REPLAY:
		phase = Phase.RECORD
		clear_tape()

func window() -> float:
	return 0.48 if misses >= 3 else 0.30

func beat() -> int:
	return int((elapsed + 0.000001) / BEAT)

func tick(dt: float) -> void:
	if phase == Phase.REPLAY:
		elapsed += dt
		loops = int((elapsed + 0.000001) / LOOP)
	elif phase == Phase.BRIDGE:
		bridge_time = minf(UNFOLD, bridge_time + dt)

func in_sync() -> bool:
	var closest := maxi(1, roundi(elapsed / LOOP))
	return absf(elapsed - closest * LOOP) <= window() + 0.000001

func strike(side: int) -> bool:
	if side == 0 and phase == Phase.RECORD:
		phase = Phase.REPLAY
		return true
	if side == 1 and phase == Phase.REPLAY:
		if in_sync():
			phase = Phase.BRIDGE
			return true
		misses += 1
	return false

func advance(distance: float) -> void:
	if phase == Phase.WON:
		return
	var limit := FINISH if phase == Phase.BRIDGE and bridge_time >= UNFOLD else EDGE
	z = clampf(z + distance, limit, START)
	if z <= FINISH:
		phase = Phase.WON
