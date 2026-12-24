extends "continuity.gd"
func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var b=app.street.life.blocks
	c.foot=true
	for i in 9:
		c.pos=b.door(i)
		app.street.use(app)
		var room=app.hunt
		var cell=room.cellar
		check(cell and cell.id==i,"cellar")
		room.pos=cell.LIFT
		room.action(app)
		check(cell.inside and room.can(room.pos),"enter")
		var grid:={Vector2i(0,19):true}
		var queue:=[Vector2i(0,19)]
		while queue:
			var here=queue.pop_back()
			for dir in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var near:Vector2i=here+dir
				if grid.has(near) or not room.can(Vector3(near.x*.25,-12.,near.y*.25)): continue
				grid[near]=true
				queue.append(near)
		for p in cell.PADS: check(grid.has(Vector2i(p.x*4,p.z*4)),"walkable")
		check(not room.can(cell.BASE),"plinth blocks")
		var before=c.coins
		for k in cell.PATH[i].size():
			room.pos=cell.target()
			if i in [1,5,8]:
				room.update_scene(.4)
				room.action(app)
				check(not cell.done and cell.step==k,"dwell")
			if i in [2,3,6]:
				for frame in 44:
					if not cell.pulse(): break
					room.update_scene(.05)
				room.action(app)
				check(not cell.done and cell.step==k,"pulse")
			for frame in 35: room.update_scene(.05)
			for frame in 44:
				if cell.pulse(): break
				room.update_scene(.05)
			room.action(app)
			app.redraw()
		room.action(app)
		check(cell.done and c.coins==before+95,"single payout")
		room.pos=cell.EXIT
		room.action(app)
		check(not cell.inside and room.can(room.pos) and room.pos==cell.LIFT,"return")
		room.leave(app)
		await process_frame
	check(Journal.new(fn).total("cellar35_")==9,"saved")
	print("Cellars35 ",passed,"/",passed+failed)
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
