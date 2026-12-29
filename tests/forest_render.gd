extends "res://tests/combat.gd"

func capture(key: String, p: Vector2):
	h.position = p
	arena.fx.camera.reset_smoothing()
	await wait(47 if key=="debug" else 7)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png("res://docs/m5/"+key+".png")==OK,key)

func _initialize():
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	change_scene_to_file("res://RowanForest.tscn")
	await process_frame
	await wait(35)
	arena = current_scene
	h = arena.hero
	await capture("entrance",Vector2(211,528))
	await capture("hidden",Vector2(765,318))
	await tap(KEY_E)
	check(arena.opened,"open")
	await capture("seal",Vector2(2032,309))
	await tap(KEY_E)
	check(current_scene==arena,"sealed")
	await tap(KEY_F3)
	await capture("debug",Vector2(1020,695))
	check(arena.debug.visible,"overlay")
	print("Forest render ",count," checks, ",failures," failed")
	quit(1 if failures else 0)
