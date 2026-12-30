extends SceneTree

func sample(label):
	for i in 12: await process_frame
	var start := Time.get_ticks_usec()
	var calls := 0.0
	for i in 90:
		await process_frame
		calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var ms := (Time.get_ticks_usec()-start)/90000.0
	var active := 0
	for node in root.find_children("*","Node",true,false):
		if node.can_process() and (node.is_processing() or node.is_physics_processing()): active += 1
	print("%s fps %.2f ms %.2f static MiB %.2f video MiB %.2f texture MiB %.2f active %d/%d draw %.1f"%[label,1000/ms,ms,OS.get_static_memory_usage()/1048576.0,Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0,Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0,active,get_node_count(),calls/90.0])

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	var w = current_scene
	await sample("Village")
	var d = w.dialogue
	var place = d.places.heroine_elysia
	w.hero.position = place.home.global_position+Vector2.DOWN*30
	w.fx.camera.reset_smoothing()
	for j in 15: await process_frame
	var opened := Time.get_ticks_usec()
	place.home.door.use(w.hero)
	while not place.home.interior.visible: await process_frame
	await RenderingServer.frame_post_draw
	print("door to first visible draw us ",Time.get_ticks_usec()-opened)
	w.hero.position = place.actor.global_position+Vector2.DOWN*24
	w.fx.camera.reset_smoothing()
	for i in 30: await process_frame
	var start := Time.get_ticks_usec()
	d.begin("heroine_elysia")
	var cpu := Time.get_ticks_usec()-start
	await RenderingServer.frame_post_draw
	print("open us ",cpu," through first draw us ",Time.get_ticks_usec()-start)
	d.reveal()
	await sample("Portrait")
	d.command("motion")
	await sample("Static")
	d.command("motion")
	d.reveal()
	d.advance()
	d.reveal()
	d.advance()
	for size in [Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(1280,720)]:
		root.size=size
		for j in 5: await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		print("window ",size," visible ",root.get_visible_rect()," image ",img.get_size())
		assert(root.size==size and img.get_height()==size.y)
		assert(img.get_width()==roundi(size.y*640.0/384) and d.ui.buttons.size()==9)
		assert(img.save_png("user://vnscale%d.png"%size.x)==OK)
	d.animated=false
	d.close()
	assert(not paused and root.content_scale_mode==Window.CONTENT_SCALE_MODE_VIEWPORT)
	# Fixed FPS may finish before the audio thread has mixed the last voice.
	d.sound.set_process(false)
	for player in d.sound.get_children(): player.stop()
	await process_frame
	OS.delay_msec(120)
	quit()
