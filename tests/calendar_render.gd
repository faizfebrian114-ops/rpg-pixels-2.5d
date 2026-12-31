extends SceneTree
var w
var c
const OUT = "res://docs/m92/"
func wait(n):
	for i in n: await process_frame
func shot(id):
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(OUT+id+".png")==OK)
	print(id," ",c.day," ",c.time_text(c.elapsed_minutes))
func tap(code):
	var e=InputEventKey.new()
	e.keycode=code
	for pressed in [true,false]:
		e.pressed=pressed
		root.push_input(e,true)
func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	w=current_scene
	c=w.clock
	var town=w.get_node("Depth/Rowan")
	w.hero.position=w.town_spawn()+Vector2(107,-83)
	w.fx.camera.reset_smoothing()
	await wait(12)
	if "--bench" in OS.get_cmdline_user_args():
		for minute in [720,1320]:
			c.elapsed_minutes=minute
			await wait(15)
			var start=Time.get_ticks_usec()
			await wait(45)
			print("Benchmark minute ",minute," FPS ",45000000.0/(Time.get_ticks_usec()-start),
				" draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				" texture MiB ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0)
		await shutdown()
		return
	# Accelerate only the calendar for a controlled comparison.
	c.calendar=c.calendar.duplicate()
	c.calendar.real_minutes_per_day=0.32
	c.elapsed_minutes=300
	for pair in [["morning",420],["noon",750],["dusk",1080],["night",1290]]:
		while c.minute<pair[1]: await process_frame
		await shot(pair[0])
	c.calendar.real_minutes_per_day=48
	await wait(24)
	tap(KEY_T)
	tap(KEY_RIGHT)
	tap(KEY_RIGHT)
	await wait(12)
	await shot("wait")
	tap(KEY_ENTER)
	await wait(24)
	var house=town.buildings.player
	w.hero.position=house.position+Vector2(0,88)
	w.fx.camera.reset_smoothing()
	await wait(12)
	await shot("house")
	Input.action_press("ui_up")
	await wait(11)
	Input.action_release("ui_up")
	await wait(3)
	tap(KEY_E)
	await wait(5)
	Input.action_press("ui_up")
	await wait(19)
	Input.action_release("ui_up")
	Input.action_press("ui_left")
	await wait(5)
	Input.action_release("ui_left")
	await wait(7)
	tap(KEY_E)
	await wait(18)
	await shot("sleep")
	print("Bed ",w.dial.sleeping," ",w.hero.position-house.position)
	if not w.dial.sleeping:
		quit(1)
		return
	tap(KEY_ENTER)
	await wait(23)
	await shot("wake")
	await shutdown()

func shutdown():
	current_scene.queue_free()
	await wait(4)
	quit()
