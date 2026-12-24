extends SceneTree
const Packet=preload("res://quest/packet.gd")
const States=preload("res://quest/session.gd")
const Style=preload("res://scripts/atelier.gd")
func _initialize():
	var s=States.new()
	s.generation=3
	s.phase=States.Phase.PLAY
	s.self_id=2
	s.members={1:true,2:true}
	var r=Packet.new()
	var b=Packet.encode(3,1,1,-1,[Vector3.ZERO,Vector3.UP,Vector3.LEFT,Vector3.RIGHT],[Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY],-1)
	assert(b.size()==69 and r.receive(s,1,b,2000))
	var c=r.cosmetic(3,1,Style.LIMIT-1,2000)
	assert(c.size()==13 and r.read_cosmetic(s,1,c,2000))
	assert(r.station_rows(s,2000)[0][11]==Style.LIMIT-1)
	assert(not r.read_cosmetic(s,1,c,3000))
	assert(not r.read_cosmetic(s,2,c,3000))
	assert(not r.read_cosmetic(s,3,c,3000))
	assert(not r.read_cosmetic(s,1,c.slice(0,12),3000))
	c.encode_u32(5,2)
	c.encode_u32(9,Style.LIMIT)
	assert(not r.read_cosmetic(s,1,c,3000))
	assert(r.read_cosmetic(s,1,r.cosmetic(3,2,0,3000),3000))
	assert(r.rows(s,3000)[0][11]==0)
	print("Quest style28 PASS")
	quit()
