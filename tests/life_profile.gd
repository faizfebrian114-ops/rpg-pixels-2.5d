extends SceneTree
func wait(n):
	for i in n: await process_frame

func _initialize():
	var start=Time.get_ticks_msec()
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	await wait(2)
	var w=current_scene
	var sim=w.life
	print("Startup ms ",Time.get_ticks_msec()-start," nodes ",get_node_count())
	w.hero.position=w.town_spawn()+Vector2(8,70)
	w.fx.camera.reset_smoothing()
	w.weather.begin("clear",900)
	var samples=["morning","approach","lunch","storm"]
	if "--crowd" in OS.get_cmdline_user_args(): samples.append("crowd")
	for sample in samples:
		if sample=="crowd":
			w.clock.set_process(false)
			var index=0
			for r in sim.people.values():
				var origin=w.town_spawn()+Vector2((index%6-3)*64,96+(index/6)*48)
				var goal=origin+Vector2(64 if index%2==0 else -64,32)
				r.actor.position=sim.routes.point(sim.routes.nearest(origin))
				r.assign(sim,r.job,sim.routes.point(sim.routes.nearest(goal)),false)
				index+=1
			sim.rebuild_active()
			assert(sim.active.size()==23)
		if sample=="approach": w.clock.jump(720-w.clock.elapsed_minutes)
		if sample=="lunch":
			for i in 400:
				if sim.social.observed>0: break
				await process_frame
		if sample=="storm":
			w.weather.begin("storm",780)
			w.weather.fade(4)
		await wait(12)
		var stamp=Time.get_ticks_usec()
		await wait(45)
		var ms=(Time.get_ticks_usec()-stamp)/45000.0
		print(sample," ms ",ms," fps ",1000/ms," active ",sim.active.size()," of ",sim.people.size(),
			" paths ",sim.routes.queries," us ",sim.routes.usec," events ",sim.social.observed,
			" calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			" tex ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0,
			" static ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0)
	var failed="--check-lunch" in OS.get_cmdline_user_args() and not sim.social.cooldown.has("lunch")
	w.queue_free()
	await wait(4)
	quit(1 if failed else 0)
