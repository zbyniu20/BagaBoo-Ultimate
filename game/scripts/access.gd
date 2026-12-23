extends RefCounted
# In-memory only. Age does not grant a room, RTC, admin or contact entitlement.
var category:="UNKNOWN"
var epoch:=0
var pending:=false
var elapsed:=0.
var delay:=0.
var bridge
var suspended:=false

static func normalize(value)->String:
	if not value is String: return "UNKNOWN"
	match value.to_upper():
		"CH","CHILD": return "CHILD"
		"TN","TEEN": return "TEEN"
		"EARLY_TEEN","LATE_TEEN": return value.to_upper()
		"AD","ADULT": return "ADULT"
	return "UNKNOWN"

func social()->bool:
	# No trusted participant/consent verifier in this candidate.
	return false

func audio()->bool:
	return social() and category=="ADULT"

func gentle()->bool:
	return category in ["UNKNOWN","CHILD"]

func reset():
	epoch+=1
	category="UNKNOWN"
	pending=false
	elapsed=0.
	delay=0.

func bind():
	if Engine.has_singleton("BagaAge"):
		bridge=Engine.get_singleton("BagaAge")
		if bridge.has_signal("age_result") and bridge.has_method("request_age"):
			bridge.connect("age_result",resolve)
		else: bridge=null

func resolve(serial:int,old,detail=null):
	if not pending or serial!=epoch or suspended: return
	pending=false
	var coarse:=normalize(old)
	var fine:=normalize(detail)
	category=coarse
	if detail!=null and detail!="":
		category=fine if coarse==fine or (coarse=="TEEN" and fine in ["EARLY_TEEN","LATE_TEEN"]) else "UNKNOWN"
	delay=30. if category=="UNKNOWN" else INF

func tick(dt:float):
	if suspended or not bridge: return
	if pending:
		elapsed+=dt
		if elapsed>=6.:
			reset()
			delay=5.
		return
	delay-=dt
	if delay>0: return
	epoch+=1
	pending=true
	elapsed=0.
	bridge.call("request_age",epoch)
