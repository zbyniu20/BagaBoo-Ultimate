extends RefCounted
# Reliable channel. Only the authenticated lobby owner publishes snapshots.
# Commands describe a single player's answer for a specific round and beat.
enum Mode { WAIT, LIVE, WON, LOST }
const COMMAND:=71
const STATE:=72
const SIZE:=28
const BEATS:=24
const WINDOW:=30000
var count:=0
var me:=0
var world:=0
var revision:=0
var round_id:=0
var beat:=0
var mode:=Mode.WAIT
var marks:=0
var strikes:=0
var seed_value:=0
var until:=0
var publish_at:=0
var retry_at:=0
var request:=PackedByteArray()
var seq:=0
var received:={}
var last_seen:={}
var on_air:=false
var next_ui:=0
var completed:=0

func configure(local:int,n:int,gen:int,t:int,keep:=false)->bool:
	if n<2 or n>6 or local<1 or local>n or gen<=0 or gen>2147483647: return false
	count=n
	me=local
	world=gen
	marks=0
	received.clear()
	last_seen.clear()
	for i in range(1,n+1): last_seen[i]=t
	request.clear()
	publish_at=t
	if local==1:
		revision+=1
		if not keep:
			mode=Mode.WAIT
			beat=0
			strikes=0
		# Keep earned checkpoints but replay the current signal with new seats.
		if mode==Mode.LIVE: until=t+WINDOW
	else:
		mode=Mode.WAIT
		revision=0
		beat=0
		strikes=0
		round_id=0
	return true

func full()->int:
	return (1<<count)-1

func done(id:int)->bool:
	return bool(marks&(1<<(id-1)))

func tone(id:int)->int:
	# Hand your neighbour their frequency. A timed visual repeat permits silent play.
	return ((seed_value+beat*7+id*13+beat*id*3)^(seed_value>>((beat+id)%16)))%4

func start(t:int)->bool:
	if me!=1 or count<2 or mode==Mode.LIVE or marks!=full(): return false
	round_id+=1
	seed_value=randi_range(1,2147483646)
	beat=0
	strikes=0
	mode=Mode.LIVE
	marks=0
	until=t+WINDOW
	changed()
	return true

func changed():
	revision+=1
	publish_at=0

func move_on(t:int):
	marks=0
	beat+=1
	if beat>=BEATS:
		mode=Mode.WON
		completed+=1
	until=t+WINDOW
	changed()

func miss(t:int):
	strikes+=1
	if strikes>=3:
		mode=Mode.LOST
		marks=0
	until=t+WINDOW
	changed()

func frame(kind:int)->PackedByteArray:
	var b:=PackedByteArray()
	b.resize(SIZE)
	b[0]=kind
	b[1]=5
	b.encode_u32(2,world)
	b.encode_u32(6,round_id)
	b[10]=beat
	b[11]=mode
	b[12]=count
	return b

func state(t:int)->PackedByteArray:
	var b:=frame(STATE)
	b.encode_u32(13,revision)
	b[17]=marks
	b[18]=strikes
	b.encode_u32(19,seed_value)
	b.encode_u16(23,clampi(until-t,0,WINDOW))
	return b

func submit(value:int,t:int)->bool:
	if count<2 or not revision or done(me) or not request.is_empty(): return false
	if value not in (range(4) if mode==Mode.LIVE else [4]): return false
	var b:=frame(COMMAND)
	seq+=1
	b.encode_u32(13,seq)
	b[17]=value
	b[18]=strikes
	if me==1: return receive(me,b,t)
	request=b
	retry_at=0
	return true

func receive(sender:int,b:PackedByteArray,t:int)->bool:
	if sender<1 or sender>count or b.size()!=SIZE or b[1]!=5 or b.decode_u32(2)!=world or b[12]!=count: return false
	var serial:=b.decode_u32(13)
	var rid:=b.decode_u32(6)
	if not serial: return false
	if b[0]==COMMAND:
		if me!=1 or rid!=round_id or b[10]!=beat or b[11]!=mode or b[18]!=strikes or serial<=received.get(sender,0) or done(sender): return false
		if mode==Mode.LIVE:
			if t>=until or b[17]>3: return false
		elif b[17]!=4: return false
		received[sender]=serial
		last_seen[sender]=t
		if mode==Mode.LIVE and b[17]!=tone(sender):
			miss(t)
			return true
		marks|=1<<(sender-1)
		if mode==Mode.LIVE and marks==full(): move_on(t)
		else: changed()
		return true
	if b[0]!=STATE or sender!=1 or me==1 or serial<revision or rid<round_id: return false
	if b[10]>BEATS or b[11]>Mode.LOST or b[17]>full() or b[18]>3 or b.decode_u16(23)>WINDOW: return false
	if (b[11]==Mode.WON)!=(b[10]==BEATS) or (b[11]==Mode.LOST)!=(b[18]==3): return false
	if rid==round_id and b[10]<beat: return false
	last_seen[sender]=t
	if serial==revision: return false
	var clear_request:=rid!=round_id or beat!=b[10] or mode!=b[11] or strikes!=b[18]
	if b[11]==Mode.WON and (mode!=Mode.WON or rid!=round_id): completed+=1
	round_id=rid
	beat=b[10]
	mode=b[11]
	revision=serial
	marks=b[17]
	strikes=b[18]
	seed_value=b.decode_u32(19)
	until=t+b.decode_u16(23)
	if clear_request or done(me): request.clear()
	return true

func tick(t:int)->PackedByteArray:
	if me==1:
		if mode==Mode.LIVE and t>=until: miss(t)
		if t>=publish_at:
			publish_at=t+500
			return state(t)
	elif not request.is_empty() and t>=retry_at:
		retry_at=t+400
		return request
	return PackedByteArray()

func summary(t:int)->String:
	var names:=""
	for id in range(1,count+1): names+="✓" if done(id) else "·"
	if mode!=Mode.LIVE:
		return ["Ready","","Signal restored","Signal lost"][mode]+"  "+names+"   %d/%d"%[beat,BEATS]
	var neighbour:=me%count+1
	var clue:="→ #%d  %s"%[neighbour,["◆","●","▲","■"][tone(neighbour)]]
	if until-t<=18000 or strikes>0: clue+="   #"+str(me)+" "+["◆","●","▲","■"][tone(me)]
	return "%02d/24  %ds  %s  %s  %d/3"%[beat+1,maxi(0,ceili((until-t)/1000.)),names,clue,strikes]
