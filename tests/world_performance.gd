extends SceneTree
# Run with graphics and no Movie Maker / fixed FPS for wall-clock samples.
func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await process_frame
	for i in 10: await process_frame
	var w = current_scene
	var h = w.hero
	var headless := DisplayServer.get_name()=="headless"
	var frames := 480 if headless else 135
	for area in ["Rowan","Crossing","Forest"]:
		if area=="Crossing":
			h.position = Vector2(3030,1230)
		if area=="Forest":
			h.position = Vector2(6970,4850)
		w.fx.camera.reset_smoothing()
		for i in 4: await process_frame
		var samples := []
		var nodes := 0
		var draws := 0
		var awake := 0
		var ram := 0.0
		w.stream.worst_us = 0
		var start := Time.get_ticks_usec()
		var last := start
		if area=="Crossing": Input.action_press("ui_right")
		for i in frames:
			await process_frame
			var now := Time.get_ticks_usec()
			samples.append((now-last)/1000.0)
			last = now
			nodes = maxi(nodes,get_node_count())
			draws = maxi(draws,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
			awake = maxi(awake,w.spawner.awake)
			ram = maxf(ram,OS.get_static_memory_usage()/1048576.0)
		Input.action_release("ui_right")
		samples.sort()
		print("%s frames %d throughput %.1f mean_ms %.2f p95 %.2f max %.2f nodes %d calls %d AI %d static_MiB %.1f sectors %d slice_peak_ms %.2f"%[area,frames,frames*1000000.0/(last-start), (last-start)/float(frames)/1000,samples[int(frames*0.95)],samples.back(),nodes,draws,awake,ram,w.stream.live.size(),w.stream.worst_us/1000.0])
	OS.delay_msec(300)
	quit()
