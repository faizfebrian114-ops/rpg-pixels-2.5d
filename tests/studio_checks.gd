extends SceneTree
var w
var hero

func wait(n):
	for i in n: await process_frame

func view():
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func depth(actor,side):
	hero.position = actor.global_position+Vector2.DOWN*16*side
	w.fx.camera.reset_smoothing()
	await wait(3)
	paused = true
	var p = Vector2i(actor.get_global_transform_with_canvas().origin)
	var front = actor if side<0 else hero
	var rear = hero if side<0 else actor
	var both = await view()
	rear.hide()
	var alone = await view()
	rear.show()
	front.hide()
	var behind = await view()
	front.show()
	var hits := 0
	var overlap_y = p.y-32 if side<0 else p.y-13
	for y in range(overlap_y-7,overlap_y+7):
		for x in range(p.x-6,p.x+6):
			if alone.get_pixel(x,y)!=behind.get_pixel(x,y) and both.get_pixel(x,y)==alone.get_pixel(x,y):
				hits += 1
	print("front pixels ",side," ",hits)
	assert(hits>20)
	paused = false

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	w = current_scene
	hero = w.hero
	await wait(6)
	var rowan = w.get_node("Depth/Rowan")
	for id in w.dialogue.places:
		var place = w.dialogue.places[id]
		var actor = place.actor
		var h = place.home
		var origin = h.global_position
		var key = place.person.art
		var target = [Vector2(83,-393),Vector2(85,-27),Vector2(77,-20)][key]
		assert(hero.test_move(Transform2D(0,origin+target),Vector2.UP*24))
		assert(hero.test_move(Transform2D(0,origin+Vector2.DOWN*25),Vector2.UP*44))
		assert(rowan.legacy_spawn(origin+target,false)==origin+Vector2.DOWN*32)
		hero.position = origin+Vector2.DOWN*29
		h.door.use(hero)
		assert(not hero.test_move(Transform2D(0,hero.position),Vector2.UP*66))
		hero.position = actor.global_position+Vector2.DOWN*29
		await wait(22)
		assert(h.inside)
		var data = w.saves.capture(w)
		assert(data.studio_revision==1 and data.pos==hero.position and w.saves.valid(data,w))
		if DisplayServer.get_name()!="headless":
			await depth(actor,-1)
			await depth(actor,1)
		hero.position = origin+Vector2.DOWN*60
		await wait(20)
		assert(not h.inside and not h.camera_owned)
		print("PASS ",id)
	# Use a fresh world for each restore, matching the normal load path.
	for revision in [false,true]:
		var spot = w.dialogue.places.heroine_scarlett
		var data = w.saves.capture(w)
		data.pos = spot.home.position+spot.actor.home
		if not revision: data.erase("studio_revision")
		change_scene_to_file("res://OpenWorld.tscn")
		await scene_changed
		w = current_scene
		w.saves.apply(w,data)
		var expected = data.pos+Vector2.DOWN*24 if revision else spot_position(w)
		assert(w.hero.position.distance_to(expected)<1)
	print("PASS old and occupied spawn recovery")
	quit()

func spot_position(world):
	return world.dialogue.places.heroine_scarlett.home.position+Vector2.DOWN*32
