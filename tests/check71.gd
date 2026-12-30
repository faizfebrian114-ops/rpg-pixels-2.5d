extends SceneTree

func tap(code):
	for pressed in [true,false]:
		var e = InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		root.push_input(e,true)
		await process_frame

func _initialize():
	change_scene_to_file("res://CryptReview.tscn")
	await scene_changed
	var p = current_scene
	for i in 4:
		await tap(KEY_1+i)
		if i<3:
			Input.action_press("ui_left")
			for t in 8: await physics_frame
			Input.action_release("ui_left")
			await process_frame
			assert(p.tracking and p.cam.position.x!=0)
		assert(p.tab==i and p.stage.depth.y_sort_enabled)
		assert(p.cam.is_current())
	await tap(KEY_Z)
	assert(p.cam.zoom==Vector2(2,2))
	await tap(KEY_SPACE)
	await tap(KEY_S)
	await tap(KEY_V)
	var k = p.king
	assert(not k.running and k.rate==.25 and not k.effects)
	assert(k.CLIPS.size()==17)
	var atlas = k.extra.texture.get_image()
	var cell = atlas.get_size()/Vector2i(k.extra.hframes,k.extra.vframes)
	for n in 21:
		var corner = Vector2i(n%4,n/4)*cell
		var bounds = atlas.get_region(Rect2i(corner,cell)).get_used_rect()
		assert(bounds.has_area() and bounds.position.x>0 and bounds.end.x<cell.x)
	var frames = {}
	var count = 0
	for j in 17:
		assert(k.clip==j)
		for idx in k.CLIPS.values()[j]:
			frames[idx] = true
			count += 1
			assert(not k.shine.visible and not k.rig.glow.is_visible_in_tree())
			if idx<0:
				assert(k.extra.visible and k.extra.frame==-idx-1 and k.shade.frame==k.extra.frame)
			else:
				assert(k.rig.visible and k.rig.sprite.frame==idx and k.rig.shade.frame==idx)
			await tap(KEY_PERIOD)
		await tap(KEY_RIGHT)
	assert(k.clip==0 and not k.cycle)
	await tap(KEY_A)
	assert(k.cycle)
	await tap(KEY_5)
	assert(not p.portal.active and not p.portal.energy.visible)
	var here = p.stage.hero.position
	await tap(KEY_E)
	for i in 45: await process_frame
	assert(p.portal.active and p.portal.power==1 and p.portal.lamp.energy>0)
	await tap(KEY_SPACE)
	var age = p.portal.age
	await tap(KEY_V)
	assert(age==p.portal.age and not p.portal.energy.visible and p.portal.lamp.energy==0)
	await tap(KEY_E)
	assert(not p.portal.active and p.portal.power==0 and p.stage.hero.position==here)
	await tap(KEY_1)
	assert(not is_instance_valid(k))
	print("PASS 5 sets, 17 clips, ",count," steps, ",frames.size()," pose indices, portal, camera and controls")
	p.score.stop()
	OS.delay_msec(400)
	for i in 6: await process_frame
	quit()
