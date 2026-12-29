extends "res://tests/combat.gd"

func shot(file: String):
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	var result = image.save_png("res://docs/m41/"+file+".png")
	check(result==OK,"capture "+file)

func _initialize():
	change_scene_to_file("res://CombatTest.tscn")
	await process_frame
	await wait(3)
	arena = current_scene
	h = arena.hero
	h.position = Vector2(399,482)
	arena.fx.camera.reset_smoothing()
	await tap(KEY_F3)
	swing(Vector2.RIGHT)
	await wait(10)
	check(h.active and h.pose.trail.get_point_count()>0 and h.weapon.struck.size()==1,"active strike")
	await shot("debug-strike")
	await wait(13)
	await tap(KEY_SPACE)
	await wait(5)
	check(h.invulnerable() and h.state==h.State.DODGE,"debug dodge")
	await shot("debug-roll")
	await wait(24)
	await tap(KEY_F3)
	h.receive(100,h.position-Vector2.RIGHT)
	await wait(36)
	check(h.state==h.State.DEATH and h.pose.body.texture==h.pose.ROLL,"fall")
	await shot("fall")
	await wait(80)
	check(h.state==h.State.MOVE and h.pose.body.texture==h.pose.WALK,"post respawn")
	print("Render ",count," checks ",failures," failed")
	quit(1 if failures else 0)
