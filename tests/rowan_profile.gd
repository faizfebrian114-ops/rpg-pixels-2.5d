extends SceneTree
func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	var w = current_scene
	var town=w.get_node("Depth/Rowan")
	for id in ["plaza","market","church"]:
		if id!="plaza": w.hero.position = town.entry(id)+Vector2.DOWN*43
		w.fx.camera.reset_smoothing()
		for n in 12: await process_frame
		var start = Time.get_ticks_usec()
		var calls := 0.0
		for n in 60:
			await process_frame
			calls+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		var ms = (Time.get_ticks_usec()-start)/60000.0
		print(id," ms ",ms," fps ",1000/ms," draw ",calls/60," MiB ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0)
	for id in ["clinic","player","elysia","scarlett","selene","store","workshop","house4","house5","house6"]:
		var b=town.buildings[id]
		b.door.use(w.hero)
		w.hero.position = b.position+Vector2.UP*43
		w.fx.camera.reset_smoothing()
		for n in 12: await process_frame
		await RenderingServer.frame_post_draw
		assert(b.inside and b.roof.modulate.a==0)
		assert(root.get_texture().get_image().save_png("res://docs/m91/C-live/inside_"+id+".png")==OK)
	print("Profile complete")
	quit()
