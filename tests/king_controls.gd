extends SceneTree

func tap(code):
	for pressed in [true,false]:
		var event = InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		root.push_input(event,true)
		await process_frame

func _initialize():
	change_scene_to_file("res://FallenKingPreview.tscn")
	await process_frame
	await process_frame
	var p = current_scene
	await tap(KEY_SPACE)
	await tap(KEY_RIGHT)
	assert(not p.playing and p.clip==1 and not p.auto)
	await tap(KEY_PERIOD)
	assert(p.king.sprite.frame==33)
	await tap(KEY_Z)
	assert(p.king.scale==Vector2.ONE)
	await tap(KEY_V)
	assert(not p.king.glow.visible)
	await tap(KEY_S)
	assert(p.speed==0.25)
	await tap(KEY_A)
	assert(p.auto)
	await tap(KEY_LEFT)
	assert(p.clip==0)
	for clip in 10:
		for frame in p.king.CLIPS.values()[clip].size():
			p.king.sample(clip,frame)
			assert(p.king.sprite.frame==p.king.shade.frame)
	print("PASS king controls and clip metadata")
	quit()
