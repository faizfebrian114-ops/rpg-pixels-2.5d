extends SceneTree
var errors := 0
func check(ok:bool,desc:String):
	if not ok:
		if errors<18: print("FAIL ",desc)
		errors+=1
func wait(n):
	for i in n: await physics_frame
func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	await wait(6)
	var old = current_scene
	old.saves.path="user://migration_fixture.sav"
	old.get_node("Depth/Rowan").homes[4].door.use(old.hero)
	old.bonds.meet("heroine_selene",0)
	old.pack.gold=417
	check(old.saves.write(old),"fixture")
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	await wait(6)
	var w = current_scene
	var town = w.get_node("Depth/Rowan")
	var h = w.hero
	w.saves.path="user://links_v3.sav"
	var data = w.saves.read("user://migration_fixture.sav",w)
	check(not data.is_empty(),"read 8.1")
	w.saves.apply(w,data)
	await wait(4)
	check(h.position==w.town_spawn() and w.pack.gold==417 and town.buildings.church.door.opened and w.bonds.records.heroine_selene.affection==3,"migrate")
	check(w.saves.write(w),"write V3")
	var saved = w.saves.read(w.saves.path,w)
	check(saved.get("doors",[])==["church"],"stable key")
	var grid = town.grid
	var start := Time.get_ticks_usec()
	for id in grid.sites:
		var goal = grid.sites[id].entry+Vector2i.DOWN
		var path = town.route(grid.gate,goal)
		check(path.size()>1,id+" no route")
		for i in range(1,path.size()):
			check(not h.test_move(Transform2D(0,path[i-1]),path[i]-path[i-1],null,0.08,true),id+" "+str(path[i]))
	print("27 paths and collision us ",Time.get_ticks_usec()-start)
	for y in [73,157]:
		h.position=Vector2(-480,y*32+16)
		await wait(50)
		Input.action_press("ui_right")
		await wait(280)
		Input.action_release("ui_right")
		print("bridge ",y," ",h.position)
		check(h.position.x>20,"bridge "+str(y))
		Input.action_press("ui_left")
		await wait(280)
		Input.action_release("ui_left")
		check(h.position.x< -400,"return")
	var people := 0
	for node in get_nodes_in_group("usable"):
		if node.has_meta("speaker"): continue
		if not node.caption.begins_with("Bicara · ") and not node.has_meta("shop") and not node.get("action"): continue
		if node.caption.begins_with("Bicara · ") or node.has_meta("shop"): people+=1
		h.position = node.global_position+Vector2(0,26)
		if node.get("action") in ["Peti","sleep"]: h.position=node.global_position+Vector2(15,0)
		if node.get("action")=="ledger": h.position=node.global_position+Vector2(-25,0)
		await wait(4)
		check(w.get_node("Focus").target==node,node.caption+" focus")
		match node.get("action"):
			"route":
				node.use(h)
				await wait(4)
				check(h.position.distance_to(node.destination)<3,"transfer")
			"clinic":
				h.stats.adjust(-45)
				node.use(h)
				check(h.stats.hp==h.stats.maximum,"clinic")
			"rest":
				h.stats.stamina=4
				node.use(h)
				check(h.stats.stamina==h.stats.max_sp,"rest")
			"ledger":
				check(node.use(h)=="Permainan disimpan.","ledger")
	print("Services and people ",people," + ",w.dialogue.places.size())
	check(people==20,"count")
	print("Links failures ",errors)
	quit(errors)
