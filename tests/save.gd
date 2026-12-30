extends "res://tests/combat.gd"
const TEST = "user://test_m6.sav"
func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await process_frame
	await wait(5)
	arena = current_scene
	var service = arena.saves
	service.path = TEST
	h = arena.hero
	arena.get_node("Depth/Rowan").homes[0].door.use(h)
	for obj in get_nodes_in_group("usable"):
		if obj.get_script()==preload("res://village/interaction/chest.gd"): obj.use(h)
	check(h.pack.count("lambang_rusa")>0,"village chest")
	h.position = Vector2(4368,457)
	arena.fx.camera.reset_smoothing()
	arena.stream.select(h.position)
	while arena.stream.queue: arena.stream.tick(h.position)
	await wait(15)
	await tap(KEY_E)
	check(h.pack.gold==30,"forest chest")
	arena.pouch(h.position+Vector2(80,0),{"Tulang":2},false)
	h.pack.equip(h.pack.find("leather_armor"))
	h.stats.hp = 71
	h.stats.stamina = 61
	h.stats.delay = 6
	arena.fx.shaking = false
	arena.spawner.slots[0].delay = 15.0
	var live = arena.spawner.slots.find_custom(func(slot): return slot.mob!=null and slot!=arena.spawner.slots[0])
	if live>=0: arena.spawner.slots[live].mob.stats.adjust(-3)
	check(live>=0,"live monster")
	var d = service.capture(arena)
	check(service.valid(d,arena),"schema")
	d.cells[0].qty = 999
	check(not service.valid(d,arena),"invalid qty")
	check(service.write(arena),"write")
	h.pack.grant({"Gold":10})
	check(service.write(arena) and service.latest(arena).gold==40,"latest")
	var f = FileAccess.open(TEST,FileAccess.WRITE)
	f.store_string("damaged file")
	f.close()
	check(service.latest(arena).get("gold")==30 and service.recovered,"backup")
	arena.menu.open()
	arena.resume_game(false)
	await scene_changed
	await wait(3)
	arena = current_scene
	h = arena.hero
	check(h.position.distance_to(Vector2(4368,457))<6 and h.stats.hp==71 and h.stats.stamina==61,"vitals")
	check(h.pack.gold==30 and h.defense==3 and not arena.fx.shaking,"gear settings")
	check(arena.get_node("Depth/Rowan").homes[0].door.opened,"door")
	check(h.pack.count("lambang_rusa")==1,"no duplicate chest")
	check(get_nodes_in_group("pouches").size()==1 and arena.opened_at.size()==1,"loot")
	await tap(KEY_E)
	check(h.pack.gold==30,"no duplicate gold")
	check(arena.spawner.slots[0].delay>0,"respawn delay")
	if live>=0: check(arena.spawner.slots[live].mob.stats.hp==d.nests[live][2],"live hp")
	DirAccess.remove_absolute(TEST+".bak")
	check(service.latest(arena).is_empty(),"no valid save")
	DirAccess.remove_absolute(TEST)
	arena.menu.open()
	arena.menu.execute("Baru")
	arena.menu.execute("Batal")
	check(current_scene==arena and paused,"cancel new")
	arena.menu.execute("Baru")
	arena.menu.execute("Ya")
	await scene_changed
	check(current_scene.pack.gold==0 and not current_scene.opened_at and not paused,"new")
	print("Save ",count," checks, ",failures," failed")
	quit(1 if failures else 0)
