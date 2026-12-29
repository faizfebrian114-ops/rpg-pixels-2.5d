extends SceneTree

func _initialize():
	change_scene_to_file("res://AssetPreviewV2.tscn")
	await process_frame
	await physics_frame
	var world = current_scene
	var actor = world.hero
	for i in 8:
		var direction := Vector2.DOWN.rotated(-i*PI/4)
		actor.position = Vector2(970,886)
		var start: Vector2 = actor.position
		var keys := []
		if direction.x > 0.5: keys.append("ui_right")
		if direction.x < -0.5: keys.append("ui_left")
		if direction.y > 0.5: keys.append("ui_down")
		if direction.y < -0.5: keys.append("ui_up")
		for key in keys: Input.action_press(key)
		for frame in 5: await physics_frame
		for key in keys: Input.action_release(key)
		assert(actor.get_node("Body").frame == i)
		assert(direction.dot((actor.position-start).normalized())>0.99)
	for door in world.HOMES:
		actor.position = door+Vector2(0,33)
		Input.action_press("ui_up")
		for frame in 42: await physics_frame
		assert(actor.position.y < door.y-50)
		Input.action_release("ui_up")
		Input.action_press("ui_down")
		for frame in 42: await physics_frame
		Input.action_release("ui_down")
		assert(actor.position.y > door.y+20)
	for p in [Vector2(936,800),Vector2(736,788),Vector2(1130,824)]:
		actor.position = p+Vector2(0,30)
		Input.action_press("ui_up")
		for frame in 24: await physics_frame
		Input.action_release("ui_up")
		assert(actor.position.y >= p.y)
	for layer in [world.get_node("Dust"),world.get_node("Paving")]:
		for cell in layer.get_used_cells():
			assert(layer.get_cell_tile_data(cell).terrain == 0)
	print("PASS: eight directions, four entrances and exits, wall, tree, well, terrain")
	quit()
