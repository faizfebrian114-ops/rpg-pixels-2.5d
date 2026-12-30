extends SceneTree

func _initialize():
	var world = preload("res://HeroinePreview.tscn").instantiate()
	root.add_child.call_deferred(world)
	await process_frame
	await physics_frame
	world.set_physics_process(false)
	world.hero.set_physics_process(false)
	world.camera.position_smoothing_enabled = false
	world.camera.offset = Vector2.ZERO
	for resident in world.cast:
		for side in [-1,1]:
			world.hero.position = resident.position + Vector2.DOWN*side*15
			world.camera.force_update_scroll()
			await RenderingServer.frame_post_draw
			var both := root.get_texture().get_image()
			var behind = world.hero if side==-1 else resident
			var front = resident if side==-1 else world.hero
			behind.hide()
			await RenderingServer.frame_post_draw
			var foremost := root.get_texture().get_image()
			behind.show()
			front.hide()
			await RenderingServer.frame_post_draw
			var rear := root.get_texture().get_image()
			front.show()
			var covered := 0
			for x in range(318,323):
				for y in range(173,182):
					if foremost.get_pixel(x,y)!=rear.get_pixel(x,y) and both.get_pixel(x,y)==foremost.get_pixel(x,y):
						covered += 1
			print(resident.actor," side ",side," front pixels ",covered)
			assert(covered>=18)
	print("PASS rendered Y-sort in both directions")
	quit()
