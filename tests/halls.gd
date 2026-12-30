extends SceneTree
var w
var home
var hero
var visual := DisplayServer.get_name()!="headless"

func wait(n):
	for i in n: await process_frame

func photo(name, pos, zoom):
	if not visual: return
	var cam = w.fx.camera
	cam.position = home.global_position+pos-hero.global_position
	cam.zoom = Vector2.ONE*zoom
	cam.reset_smoothing()
	await wait(10)
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://docs/m8final/"+name+".png")==OK)

func walk(target:Vector2):
	for i in 180:
		var diff = target-home.to_local(hero.global_position)
		if diff.length()<4: return
		var action = ("ui_right" if diff.x>0 else "ui_left") if abs(diff.x)>abs(diff.y) else ("ui_down" if diff.y>0 else "ui_up")
		Input.action_press(action)
		await physics_frame
		Input.action_release(action)
	print("stuck ",home.to_local(hero.global_position)," target ",target)
	quit(1)
	await process_frame
	assert(false)

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	w = current_scene
	hero = w.hero
	if visual:
		w.get_node("UI").hide()
		w.get_node("Focus").hide()
	await wait(6)
	for idx in [0,4]:
		home = w.get_node("Depth/Rowan").homes[idx]
		var label = "church" if idx else "guild"
		var old = w.saves.capture(w)
		old.erase("relationships")
		old.pos = home.position+Vector2.UP*120
		assert(w.get_node("Depth/Rowan").legacy_spawn(old.pos)==home.position+Vector2.DOWN*32)
		var center = Vector2(-32,-265) if idx else Vector2(0,-155)
		hero.position = home.position+Vector2.DOWN*32
		await wait(10)
		assert(w.get_node("Focus").target==home.door)
		await photo(label+"_outside",center,0.47 if idx else 0.74)
		Input.action_press("ui_up")
		await wait(28)
		Input.action_release("ui_up")
		assert(hero.position.y>=home.position.y)
		home.door.use(hero)
		await walk(Vector2(0,-65))
		await wait(12)
		assert(home.inside and home.roof.modulate.a==0)
		await photo(label,center,0.55 if idx else 0.88)
		if "--photos" in OS.get_cmdline_user_args(): continue
		var route = [Vector2(0,-343),Vector2(-34,-343),Vector2(-34,-405),Vector2(-177,-405)] if idx else [Vector2(0,-108),Vector2(-57,-108),Vector2(-57,-153),Vector2(-102,-153),Vector2(-102,-62),Vector2(-185,-62),Vector2(-185,-55),Vector2(-225,-55),Vector2(-225,-142),Vector2(-186,-142),Vector2(-186,-231)]
		for point in route:
			await walk(point)
			if point==Vector2(0,-108):
				await wait(3)
				assert(w.get_node("Focus").target==home.board and home.board.use(hero)!="")
		route.reverse()
		for point in route: await walk(point)
		if not idx:
			await walk(Vector2(57,-108))
			await walk(Vector2(57,-155))
			await walk(Vector2(170,-155))
			await walk(Vector2(57,-155))
			await walk(Vector2(57,-65))
		await walk(Vector2(0,-65))
		await walk(Vector2(0,54))
		await wait(12)
		assert(not home.inside and home.roof.modulate.a==1)
		print("PASS ",label)
	quit()
