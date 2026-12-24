extends RefCounted
# Produce physical samples only. No writes to game state.
static func lane(c)->int:
	match c.id:
		14: return 1-c.side if c.phase else -1
		15: return c.side if c.value==3 else -1
		2,8,31: return 1-c.side if c.phase>=(2 if c.id==31 else 1) else -1
		13,21,44: return c.side
		17:
			if c.phase<c.leg+2 and c.prev_foot<0: return c.pattern[c.phase]
	return -1

static func key(c)->int:
	var t:float=c.beat()
	var safe:=t>.38 and t<.7
	var s:int=c.side
	var p:int=c.phase
	var v:int=c.value
	if c.penalty>0.: return -1
	if c.last>=0 and c.id not in [13,20,26,35,38,44]: return -1
	match c.id:
		1: return int(v<0) if v else -1
		8: return s if not p else 1-s if c.progress>=.45 else -1
		2,16: return s if not p else -1
		3: return c.pattern[p] if safe else -1
		4: return int(v>1)
		5: return (s+1+c.roll%3)%2
		6: return 0 if t>.25 and t<.42 else -1
		7: return v
		9: return 1-s if p else s if t>.6 else -1
		10: return int(v==1)
		11: return int(v<0) if v else 1 if safe else -1
		12: return int(p<1+s)
		13: return s if int(t<=.5)==s else -1
		14: return s if not p else 1-s if safe else -1
		15: return -1 if v==3 else 1 if v in [1,2] else 0
		17: return c.pattern[p-1] if p==c.leg+2 else -1
		18: return int(v<0) if not p else 1 if t>.77 else -1
		19: return 0 if v>=3 else -1
		20: return s if not p else 1-s
		21: return -1
		22: return s
		23: return int(t<.5) if t>.12 and t<.86 else -1
		24: return [0,1,s][p]
		25: return 0 if not p else 1-s
		26: return p%2 if c.progress<=0. else -1
		27: return int((v==2 and p%2==0) or (v==1 and p%2==1))
		28: return c.pattern[c.roll%(2+c.leg)] if c.clock>2.1 else -1
		29: return -1 if p==2 and not safe else 1-c.pattern[p] if p==1 else c.pattern[p]
		30: return s if c.clock>1.7 else -1
		31: return s if p<2 or c.prev_foot==1-s else -1
		32: return s if not p or safe else -1
		33: return int(v==2)
		34: return int(v<0)
		35: return -1 if p and safe else s
		36: return int((c.roll+3*p)%5>=3)
		37: return s if p!=1 else 1-s if c.clock>1.55 else -1
		38: return 0 if p%2==0 else -1
		39: return s if p==1 else 1-s
		40: return int(v<2) if v!=2 else -1
		41: return -1 if p==s+1 else c.pattern[p]
		42: return int(c.progress>.65)
		43: return s if not p else 1-s if p==2 else -1
		44: return 1-s
		45: return s if not p else 1-s if p==1 else 0 if not safe and t<.32 else -1
	return -1

static func position(c)->Vector3:
	var side:=lane(c)
	if c.id==40 and c.value==2: return c.origin+Vector3.BACK
	return c.origin+c.right*(.31*(2*side-1) if side>=0 else 0.)

static func hands(c,pos:Vector3)->Array:
	var a:=[Vector3.UP*1.35,Vector3.UP*1.35]
	var i:=key(c)
	if i>=0: a[i]=c.pad(i)-pos
	return a

static func dive_input(d,app)->bool:
	var stage=d.stage
	d.action(app)
	if d.lock.opened: return false
	var c=d.trial27
	for frame in 180:
		var gap:Vector3=position(c)-d.pos
		var axis:=(Vector2(gap.x,-gap.z)/.195).limit_length()
		d.tick(app,.06,axis,hands(c,d.pos),[0.,0.],[true,true])
		if c.solved or d.stage!=stage: break
	return d.stage!=stage or c.solved
