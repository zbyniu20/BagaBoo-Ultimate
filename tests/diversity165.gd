extends SceneTree
const Drive=preload("driver125.gd")
const S=preload("res://scripts/signal120.gd")
func begin(k,b,s,dt):
	var trial=S.new()
	trial.id=k
	trial.seed_id=s+k
	for p in [0,b,0]: trial.simulate(dt,p)
	return trial
func _initialize():
	var bad=0
	for rate in [20,60,72,90,120]:
		var dt=1./rate
		for s in [136,137]:
			var pairs=[]
			for b in [1,2]:
				for i in range(1,36):
					var r=begin(i,b,s,dt)
					var tape=Drive.play(r,dt)
					if not r.solved or r.errors: bad+=1
					for j in range(1,36):
						if j==i: continue
						var other=begin(j,b,s,dt)
						for p in tape:
							other.simulate(dt,p)
							if other.errors or other.solved: break
						if other.solved and not other.errors: pairs.append([i,j,b])
			bad+=pairs.size()
			print("PAIRS165 ",rate," ",s," ",pairs)
	print("DIVERSITY165 failures ",bad)
	quit(int(bad>0))
