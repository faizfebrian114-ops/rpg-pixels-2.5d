extends SceneTree

func _initialize():
	change_scene_to_file("res://CryptReview.tscn")
	await scene_changed
	var p = current_scene
	for i in 5:
		p.select(i)
		if i==4: p.portal.activate(true)
		for t in 30: await process_frame
		var ms = []
		var calls = 0.
		var last = Time.get_ticks_usec()
		for t in 120:
			await process_frame
			var now = Time.get_ticks_usec()
			ms.append((now-last)*.001)
			last = now
			calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		var active = 0
		for n in root.find_children("*","Node",true,false):
			if n.can_process() and (n.is_processing() or n.is_physics_processing()): active+=1
		ms.sort()
		var mean = ms.reduce(func(a,b): return a+b)/ms.size()
		print("%s | %.1f | %.2f | %.2f | %.2f | %.1f | %.1f | %d/%d"%[p.TITLES[i],1000/mean,mean,ms[113],ms.back(),OS.get_static_memory_usage()/1048576.,calls/ms.size(),active,get_node_count()])
	p.score.stop()
	p.audio.stop()
	p.portal.audio.stop()
	OS.delay_msec(400)
	for t in 6: await process_frame
	quit()
