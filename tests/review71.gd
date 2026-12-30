extends SceneTree
func _initialize():
	change_scene_to_file("res://CryptReview.tscn")
	await scene_changed
	var p = current_scene
	p.ui.hide()
	for i in 5:
		p.select(i)
		if i==4: p.portal.activate(true)
		if i==3:
			p.king.select(2)
			p.king.cursor = 6
			p.king.running = false
			p.king.sample()
		for t in (48 if i==4 else 7): await process_frame
		for zoom in [1,2]:
			p.zoomed = zoom==2
			p.focus()
			for t in 2: await process_frame
			await RenderingServer.frame_post_draw
			var path = "res://docs/m71/%s_after_%d.png"%["ABCDE"[i],zoom]
			var result = root.get_texture().get_image().save_png(path)
			assert(result==OK)
	print("Captured 10 views")
	p.score.stop()
	p.audio.stop()
	p.portal.audio.stop()
	OS.delay_msec(350)
	for i in 5: await process_frame
	quit()
