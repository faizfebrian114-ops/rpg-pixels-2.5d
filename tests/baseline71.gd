# Capture the unmodified M7 game in isolated fixtures. Never write a game save.
extends SceneTree

func capture(key,cam,p):
	for zoom in [1,2]:
		cam.zoom = Vector2.ONE*zoom
		cam.global_position = p
		cam.reset_smoothing()
		await process_frame
		await RenderingServer.frame_post_draw
		var out = "res://docs/m71/%s_before_%d.png"%[key,zoom]
		assert(root.get_texture().get_image().save_png(out)==OK)

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	for i in 6: await process_frame
	var w = current_scene
	w.get_node("UI").hide()
	w.hero.position = Vector2(11920,1000)
	w.stream.select(w.hero.position)
	while not w.stream.queue.is_empty(): w.stream.tick(w.hero.position)
	var cam = Camera2D.new()
	w.add_child(cam)
	cam.make_current()
	w.hero.set_physics_process(false)
	w.hero.pose.animate()
	w.spawner.timer = -100
	await capture("A",cam,Vector2(11920,927))
	w.enter_crypt()
	var z = w.interior
	for m in z.foes: m.process_mode = Node.PROCESS_MODE_DISABLED
	for key in ["B","C","E"]:
		var p = z.pos(52,70) if key=="B" else z.pos(52,8)
		if key=="E": p+=Vector2(198,40)
		w.hero.position = p+Vector2(0,94)
		await capture(key,cam,p)
	change_scene_to_file("res://FallenKingPreview.tscn")
	await scene_changed
	for zoom in [1,2]:
		current_scene.zoom = zoom
		current_scene.playing = false
		await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://docs/m71/D_before_%d.png"%zoom)==OK)
	quit()
