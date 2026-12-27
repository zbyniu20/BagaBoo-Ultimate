extends SceneTree
# Original periodic packed substrate texture. Mipmaps are built once on import.
const N=384
func _initialize():
	var img=Image.create(N,N,false,Image.FORMAT_RGB8)
	var noise=FastNoiseLite.new()
	noise.seed=590064
	noise.frequency=.021
	noise.fractal_octaves=5
	var rng=RandomNumberGenerator.new()
	rng.seed=64
	for j in N:
		var b=float(j)/N
		for i in N:
			var a=float(i)/N
			var x=a*TAU
			var y=b*TAU
			var t=lerpf(lerpf(noise.get_noise_2d(i,j),noise.get_noise_2d(i-N,j),a),lerpf(noise.get_noise_2d(i,j-N),noise.get_noise_2d(i-N,j-N),a),b)
			var knot=sin(2*x+sin(y)*1.3)+sin(3*y)*.42
			var ripple=sin(x*21.+5.*knot+t*4.)
			var dust=rng.randf()-.5
			var coarse=clampf(.48+.71*t+.144*dust+.047*ripple,.0,1.)
			var line=sin(x*76.+sin(3.*y+x)*3.2+5.*t+knot*9.)
			var grain=.5+.153*line+.162*ripple+.32*t+.12*dust
			var wear=.49+.47*t+.165*sin(x*5.+y*4.+t*9.)+.27*dust
			img.set_pixel(i,j,Color(coarse,grain,wear))
	quit(img.save_png("res://assets/fibres64.png"))
