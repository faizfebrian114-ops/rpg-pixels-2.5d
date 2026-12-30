extends SceneTree

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	await physics_frame
	var w = current_scene
	w.saves.path = "user://royal_path_test.sav"
	w.crypt_flags = {"sanctuary":true,"key":true,"elite":true}
	w.enter_crypt()
	var z = w.interior
	for i in 4: await physics_frame
	for id in ["secret","iron","shortcut","oath","crown"]:
		w.hero.position = z.gates[id].position+Vector2(0,-30)
		z.use()
		assert(not z.gates.has(id))
	var origin = z.nearest(z.pos(52,98))
	for room in z.layout.ROOMS:
		var p = z.layout.ROOMS[room].get_center()
		assert(not z.nav.get_id_path(origin,z.nearest(z.pos(p.x,p.y))).is_empty())
	for t in z.layout.tiles:
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.LEFT]:
			if t+d in z.layout.tiles: continue
			var from = z.pos(t.x,t.y)
			var ray = PhysicsRayQueryParameters2D.create(from,from+Vector2(d)*48,1)
			assert(not w.get_world_2d().direct_space_state.intersect_ray(ray).is_empty())
	var pier = z.design.veils[0]
	w.hero.position = pier.position-Vector2(0,32)
	for i in 14: await physics_frame
	assert(pier.modulate.a<.5)
	w.hero.position = z.pos(52,98)
	for i in 14: await physics_frame
	assert(pier.modulate.a==1)
	print("PASS 9 rooms, gates, boundary rays, occlusion")
	z.score.stop()
	OS.delay_msec(400)
	for i in 6: await process_frame
	quit()
