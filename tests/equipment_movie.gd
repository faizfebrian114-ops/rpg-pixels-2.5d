extends "res://tests/combat_movie.gd"

func _initialize():
	if "--gameplay" in OS.get_cmdline_user_args():
		change_scene_to_file("res://CombatTest.tscn")
		await hold(4)
		arena = current_scene
		h = arena.hero
		await walk(Vector2(394,482),false)
		for i in 3:
			slash(arena.foes[0])
			await hold(10)
		await hold(17)
		print("Dummy HP ",arena.foes[0].stats.hp)
		await walk(Vector2(466,525),false)
		await walk(Vector2(788,478),true)
		await fight(arena.foes[1])
		await hold(22)
	elif "--block" in OS.get_cmdline_user_args():
		change_scene_to_file("res://CombatTest.tscn")
		await hold(4)
		arena = current_scene
		h = arena.hero
		h.position = Vector2(470,550)
		arena.hud.hide()
		arena.fx.camera.zoom = Vector2(4,4)
		arena.fx.camera.position_smoothing_enabled = false
		arena.fx.camera.position = Vector2(0,-20)
		await hold(9)
		for i in 8:
			var target := InputEventMouseButton.new()
			target.position = h.get_global_transform_with_canvas()*Vector2(0,-18)+Vector2.DOWN.rotated(-i*PI/4)*90
			target.button_index = MOUSE_BUTTON_RIGHT
			target.pressed = true
			root.push_input(target,true)
			await hold(15)
			await RenderingServer.frame_post_draw
			assert(h.direction_index()==i and h.state==h.State.BLOCK)
			root.get_texture().get_image().save_png("res://docs/m42/block-%d.png"%i)
			if i in [2,5]: h.receive(10,h.position+h.face*30)
			await hold(15)
		button(arena.foes[0],MOUSE_BUTTON_RIGHT,false)
		await hold(12)
	else:
		change_scene_to_file("res://AttackAnimationPreview.tscn")
		await hold(2)
		var p = current_scene
		p.guides = false
		p.hitbox = false
		p.dummy.hide()
		p.h.pose.show_trail = false
		p.playing = false
		for j in 2:
			for i in 3:
				p.select(3+i,2)
				var t: Vector3 = p.B.SWINGS[i]
				for k in ceili(120*(t.x+t.y+t.z)):
					p.clock = k/120.0
					p.sample()
					await hold(1)
				await hold(6)
	# Fixed FPS tests can finish before the audio thread drains.
	OS.delay_msec(500)
	quit()
