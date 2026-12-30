extends SceneTree
func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	for i in 6: await process_frame
	var w = current_scene
	w.hero.position = Vector2(11920,1022)
	w.stream.select(w.hero.position)
	while w.stream.queue: w.stream.tick(w.hero.position)
	w.fx.camera.reset_smoothing()
	for j in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/royal/Ruins.png")
	w.enter_crypt()
	var z = w.interior
	w.left = 0
	for key in ["Entrance","Forgotten Hall","Royal Crypt","Guardian Chamber","Sanctuary","Throne Room","Chapel of Keys","Vault of Ash","Watch Gallery","map"]:
		if key=="map": z.map.show()
		else:
			var c=z.layout.ROOMS[key].get_center()
			w.hero.position=z.pos(c.x,c.y+2)
			if key=="Throne Room": w.hero.position=z.pos(52,9)
			if key=="Sanctuary": w.hero.position=z.pos(52,39)
			if key=="Entrance": w.hero.position=z.pos(52,94)
			if key=="Guardian Chamber": w.hero.position=z.pos(87,77)
			if key=="Vault of Ash": w.hero.position=z.pos(11,95)
			if key=="Watch Gallery": w.hero.position=z.pos(85,48)
			if key=="Chapel of Keys": w.hero.position=z.pos(21,50)
			if key=="Forgotten Hall": w.hero.position=z.pos(52,69)
			w.fx.camera.reset_smoothing()
		w.left=0
		for j in 4: await process_frame
		await RenderingServer.frame_post_draw
		var saved = root.get_texture().get_image().save_png("res://docs/royal/"+key.replace(" ","_")+".png")
		assert(saved==OK)
	z.score.stop()
	OS.delay_msec(350)
	for j in 5: await process_frame
	quit()
