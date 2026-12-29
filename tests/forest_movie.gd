extends "res://tests/combat_movie.gd"
func _initialize():
	if DisplayServer.get_name()=="headless":
		push_error("Use a graphical display to capture frames")
		quit(1)
		return
	change_scene_to_file("res://RowanForest.tscn")
	await hold(15)
	arena = current_scene
	h = arena.hero
	for kind in ["slime","wolf","goblin","orc","bone","archer"]:
		var mob
		for m in arena.foes:
			if m.spec.kind==kind and m.stats.hp:
				mob = m
				break
		if not mob: continue
		var start: Vector2 = mob.position-Vector2(161 if kind=="archer" else 96,0)
		h.position = start
		arena.fx.camera.reset_smoothing()
		var shot := false
		var guarded := false
		for i in 144:
			if not is_instance_valid(mob) or not mob.stats.hp: break
			if i==15 or (mob.state==mob.State.WINDUP and mob.age>mob.spec.timing.x*0.75 and not shot):
				shot = mob.state==mob.State.WINDUP and mob.age>mob.spec.timing.x*0.75
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://docs/m5/"+kind+".png")
			if mob.state==mob.State.WINDUP and not guarded:
				button(mob,MOUSE_BUTTON_RIGHT,true)
				guarded = true
			if i>60 or (guarded and mob.state==mob.State.RECOVERY and kind!="archer"):
				button(mob,MOUSE_BUTTON_RIGHT,false)
				var delta: Vector2 = mob.position-h.position
				for a in ["ui_left","ui_right","ui_up","ui_down"]: Input.action_release(a)
				if delta.length()<47:
					if i%3==0: slash(mob)
				else:
					if absf(delta.x)>15: Input.action_press("ui_right" if delta.x>0 else "ui_left")
					if absf(delta.y)>15: Input.action_press("ui_down" if delta.y>0 else "ui_up")
			await process_frame
		for a in ["ui_left","ui_right","ui_up","ui_down"]: Input.action_release(a)
		button(mob,MOUSE_BUTTON_RIGHT,false)
		print(kind," hp ",mob.stats.hp," hero ",h.stats.hp," wind ",shot)
		await hold(18)
		if h.stats.hp<65:
			key(KEY_Q,true)
			await hold(2)
			key(KEY_Q,false)
	print("pickup ",arena.bag)
	OS.delay_msec(500)
	quit()
