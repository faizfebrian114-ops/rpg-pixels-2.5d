extends "res://tests/combat.gd"
func capture(key: String):
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png("res://docs/m51/"+key+".png")==OK,key)

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await process_frame
	await wait(6)
	arena = current_scene
	h = arena.hero
	await capture("rowan")
	await tap(KEY_M)
	await capture("map")
	await tap(KEY_M)
	for item in [["outskirts",109,36],["outer",147,40],["river",180,48],["deep",224,155],["orc",330,264],["ruins",370,33],["tower",327,44],["cart",144,43],["rune",151,89]]:
		var dest := Vector2(item[1]*32+16,item[2]*32+16)
		if item[0]=="river": dest = arena.atlas.bridges[0]+Vector2(55,0)
		# Start outside view of the habitat to respect suppression of visible spawns.
		h.position = dest-Vector2(535,0)
		arena.fx.camera.reset_smoothing()
		arena.stream.select(h.position)
		while not arena.stream.queue.is_empty(): arena.stream.tick(h.position)
		await wait(16)
		h.position = dest
		arena.fx.camera.reset_smoothing()
		arena.stream.select(dest)
		while not arena.stream.queue.is_empty(): arena.stream.tick(dest)
		await wait(18)
		await capture(item[0])
	print("World render ",count," checks, ",failures," failed")
	quit(failures)
