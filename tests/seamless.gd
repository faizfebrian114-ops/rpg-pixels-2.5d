extends "res://tests/combat.gd"
var stream
var cam
var hero_id: int

# Isolated fixtures. Only journey.gd records the uninterrupted trip.
func visit(p: Vector2):
	h.position = p
	cam.reset_smoothing()
	await wait(2)
	for i in 400:
		if stream.queue.is_empty(): break
		await wait(1)
	check(stream.queue.is_empty() and stream.ready_at(Vector2i(p/1024)),"preload")
	check(current_scene==arena and h.get_instance_id()==hero_id and cam==root.get_camera_2d(),"identity")
	await wait(16)

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await process_frame
	await wait(5)
	arena = current_scene
	h = arena.hero
	hero_id = h.get_instance_id()
	cam = arena.fx.camera
	stream = arena.stream
	check(get_nodes_in_group("player").size()==1,"single player")
	var shield = h.pose.shield
	var door = arena.get_node("Depth/Rowan").homes[0].door
	await visit(Vector2(1392,1420))
	await tap(KEY_E)
	check(door.opened,"door")
	await tap(KEY_M)
	check(arena.chart.visible,"map")
	await tap(KEY_M)
	check(not arena.chart.visible,"close")
	await visit(Vector2(3060,1180))
	h.stats.hp = 73
	h.stats.stamina = 62
	h.stats.delay = 5
	Input.action_press("ui_right")
	for i in 91:
		await wait(1)
		check(stream.ready_at(Vector2i(h.position/1024)) and h.stats.hp==73 and h.stats.stamina==62 and h.pose.shield==shield,"border")
	Input.action_release("ui_right")
	check(h.position.x>3200 and arena.region_id==1,"cross")
	var slot = arena.spawner.slots[0]
	check(slot.mob!=null,"slime in active habitat")
	slot.mob.stats.adjust(-7)
	await visit(Vector2(4368,457))
	await tap(KEY_E)
	check(arena.bag.get("Gold")==30,"treasure")
	var cid = Vector2i(h.position/1024)
	for crossing in arena.atlas.bridges:
		await visit(crossing-Vector2(150,0))
		Input.action_press("ui_right")
		await wait(154)
		Input.action_release("ui_right")
		check(h.position.x>crossing.x+122,"bridge crossing "+str(crossing))
		check(not arena.nav.get_id_path(arena.nearest(crossing-Vector2(144,0)),arena.nearest(crossing+Vector2(144,0))).is_empty(),"nav crossing")
	await visit(Vector2(arena.atlas.river(1900)-126,1900))
	Input.action_press("ui_right")
	await wait(80)
	Input.action_release("ui_right")
	check(h.position.x<arena.atlas.river(1900)-42,"bank collision")
	for point in [Vector2(7310,5000),Vector2(10560,8460),Vector2(11100,1510)]:
		await visit(point)
		check(stream.live.size()<26,"bounded")
	check(not stream.live.has(cid) and slot.mob==null,"eviction")
	await visit(Vector2(4368,457))
	await tap(KEY_E)
	check(arena.bag.get("Gold")==30 and stream.live[cid].chests.values()[0].texture==VillageArt.texture("opened"),"opened persists")
	await visit(Vector2(3000,1160))
	check(slot.mob!=null and slot.mob.stats.hp==18,"sleep hp")
	await visit(Vector2(1392,1420))
	check(door.opened and arena.bag.get("Gold")==30,"village state and bag")
	print("Sectors loaded ",stream.loaded," evicted ",stream.evicted," peak ",stream.high_water," max build slice us ",stream.worst_us)
	print("Seamless ",count," checks, ",failures," failed")
	quit(1 if failures else 0)
