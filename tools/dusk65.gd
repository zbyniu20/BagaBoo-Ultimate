extends SceneTree
# Original equirectangular cloud and starlight cover. Run once in Godot 4.8.
func _initialize():
	for town in [false,true]:
		var w=2048 if town else 1024
		var h=w/2
		var tex=Image.create(w,h,false,Image.FORMAT_RGBA8)
		var noise=FastNoiseLite.new()
		noise.seed=9165
		noise.frequency=.01
		noise.fractal_octaves=5
		noise.fractal_gain=.56
		var rng=RandomNumberGenerator.new()
		rng.seed=562
		for x in w:
			var u=x*TAU/w
			var dx=cos(u)
			var dz=sin(u)
			for y in range(h/2+1):
				var v=(.5-float(y)/h)*PI
				var sy=sin(v)
				var sc=cos(v)*.77/(.19+sy)
				var n=noise.get_noise_3d(dx*sc*290,sy*221,dz*sc*290)
				var f=smoothstep(-.19,.43,n)
				var stripe=exp(-absf(sy-.168)*4.45)
				var violet=Color("302953" if town else "31305e")
				var pink=Color("d77768" if town else "aa657e")
				var paint=violet.lerp(pink,.94*stripe*(.47+.53*dx)*f)
				paint.a=clampf(.53*f+.4*stripe*f,0.,.85) if town else .35*f
				if y>5 and rng.randf()<.003*sc and sy>.078 and f<.5:
					paint=Color(1.,.94,.78,rng.randf_range(.43,1.))
				if town:
					var light=maxf(.0,cos(v)*(.794*dx-.515*dz)+.321*sy)
					var glow=pow(light,38.)
					paint=paint.lerp(Color("ff9982"),.60*glow)
					if light>.9962:
						paint=Color("ffe7ba").lerp(pink,.30*f)
				tex.set_pixel(x,y,paint)
		if town:
			for i in 156:
				var x=rng.randi_range(0,w-17)
				var wide=rng.randi_range(5,16)
				var size=rng.randi_range(8,42)
				var z=h/2-size
				var color=Color(.081,.105,.195,.68)
				tex.fill_rect(Rect2i(x,z,wide,size),color)
				if i%4==0: tex.fill_rect(Rect2i(x+2,z-5,wide-3,6),color)
				for k in range(2,size,4):
					if rng.randf()>.3:tex.fill_rect(Rect2i(x+1,z+k,wide-2,1),Color(.96,.61,.47,.42))
		var file="res://assets/"+("harbor65.png" if town else "dusk65.png")
		if tex.save_png(file)!=OK:
			quit(1)
			return
	quit()
