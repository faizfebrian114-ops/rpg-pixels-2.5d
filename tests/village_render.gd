extends SceneTree

var hero
var camera

func visit(p: Vector2):
	hero.position = p
	camera.force_update_scroll()
	camera.reset_smoothing()
	await create_timer(0.28).timeout

func capture(key: String):
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	var result = img.save_png("res://docs/m3/"+key+".png")
	assert(result==OK)
	print(key," ",hero.position," ",hero.velocity," frame ",hero.get_node("Body").frame)

func visibility_test(foot: Vector2) -> int:
	await visit(foot)
	hero.get_node("Body").frame = 0
	hero.set_physics_process(false)
	await RenderingServer.frame_post_draw
	var before = root.get_texture().get_image()
	hero.get_node("Body").hide()
	await RenderingServer.frame_post_draw
	var after = root.get_texture().get_image()
	var changed := 0
	for x in range(309,331):
		for y in range(154,186):
			if before.get_pixel(x,y)!=after.get_pixel(x,y): changed+=1
	hero.get_node("Body").show()
	hero.set_physics_process(true)
	return changed

func _initialize():
	change_scene_to_file("res://PlayableVillage.tscn")
	await process_frame
	await process_frame
	hero = current_scene.get_node("Depth/Player")
	camera = hero.get_node("Camera2D")
	await visit(Vector2(1456,1518))
	await capture("square")
	await visit(Vector2(1392,1432))
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.pressed = true
	Input.parse_input_event(e)
	await process_frame
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	Input.action_press("ui_up")
	for frame in 37: await physics_frame
	Input.action_release("ui_up")
	await create_timer(0.5).timeout
	assert(current_scene.homes[0].inside)
	await capture("guild")
	await visit(Vector2(2448,1654))
	await capture("forest")
	await visit(Vector2(861,2072))
	await capture("farm")
	await visit(Vector2(925,1698))
	Input.action_press("ui_right")
	for frame in 34: await physics_frame
	var lag: float = hero.position.x-camera.get_screen_center_position().x
	assert(lag>1 and lag<28)
	await capture("walk")
	Input.action_release("ui_right")
	await create_timer(0.7).timeout
	assert(camera.get_screen_center_position().distance_to(hero.position)<2)
	await visit(Vector2(1301,1517))
	await capture("board")
	var behind = await visibility_test(Vector2(1530,1423))
	var front = await visibility_test(Vector2(1530,1475))
	print("Y-sort body pixels behind/front ",behind," / ",front," camera lag ",lag)
	assert(front>250 and behind<front*0.65)
	quit()
