extends SceneTree

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	var w = current_scene
	w.saves.path = "user://perf_royal.sav"
	var names = ["Ruins","Hall","Throne","Fight"]
	for i in 4:
		if i==0:
			w.hero.position = Vector2(11920,1010)
			w.stream.select(w.hero.position)
			while w.stream.queue: w.stream.tick(w.hero.position)
		if i==1:
			w.crypt_flags = {"sanctuary":true,"crown":true}
			w.enter_crypt()
			w.hero.position = w.interior.pos(52,72)
		if i==2: w.hero.position = w.interior.pos(52,13)
		if i==3:
			w.hero.position = w.interior.pos(52,12)
			await physics_frame
			await physics_frame
			w.interior.boss.engage()
		w.fx.camera.reset_smoothing()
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
		print("%s | %.1f | %.2f | %.2f | %.2f | %.1f | %.1f | %d/%d"%[names[i],1000/mean,mean,ms[113],ms.back(),OS.get_static_memory_usage()/1048576.,calls/ms.size(),active,get_node_count()])
	w.interior.score.stop()
	w.interior.sfx.stop()
	OS.delay_msec(400)
	for t in 6: await process_frame
	quit()
