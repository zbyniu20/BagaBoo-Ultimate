extends SceneTree
const C=preload("res://scripts/charts80.gd")
const T=preload("res://scripts/tide.gd")
var n=0
var bad=0
func ck(ok,msg):
	n+=1
	if not ok:
		bad+=1
		if bad<6: printerr("FAIL ",msg)
func _initialize():
	ck(T.FLEET.size()==30,"fleet")
	var c=T.new()
	for i in 30:
		c.restore([1<<i,i,0,15,0,0])
		ck(c.vehicle==i and c.owned&(1<<i),"garage "+str(i))
	for x in [-251,251]:
		ck(not C.clear_land(Vector3(x,0,0)),"edge")
	for i in 80:
		ck(C.region(C.site(i))==i%12 and C.clear_land(C.site(i)),"point")
	for k in range(1,8):
		for i in [0,36,60,100,50,20,40,12][k]:
			for j in (3 if k==4 else 6):
				var p=C.target(k,i,j)
				ck(C.clear_land(p) if k<5 else T.Coast.passage(p,true,true),[k,i,j,p])
	print("Charts ",n-bad,"/",n)
	quit(int(bad>0))
