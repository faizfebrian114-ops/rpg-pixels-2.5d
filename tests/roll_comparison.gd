extends SceneTree
func _initialize():
	change_scene_to_file("res://CombatTest.tscn")
	for n in 8: await process_frame
	var h = current_scene.hero
	h.position = Vector2(349,572)
	current_scene.fx.camera.reset_smoothing()
	for n in 9: await process_frame
	Input.action_press("ui_right")
	for n in 4: await process_frame
	for down in [true,false]:
		var e := InputEventKey.new()
		e.keycode = KEY_SPACE
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame
	for n in 12: await process_frame
	Input.action_release("ui_right")
	for n in 10: await process_frame
	quit()
