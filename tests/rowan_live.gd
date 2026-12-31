extends SceneTree
const OUT = "res://docs/m91/C-live/"
var w
var town
var h
var cam
var render := DisplayServer.get_name()!="headless"
var photos := "--photos" in OS.get_cmdline_user_args()
var movie := "--film" in OS.get_cmdline_user_args()
var errors := 0

func wait(n):
	for i in n: await process_frame

func check(ok:bool,s:String):
	if not ok:
		print("FAIL ",s)
		errors+=1

func arrive(p):
	h.position = p
	cam.reset_smoothing()
	await wait(5)

func shot(id):
	if not render or movie: return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png(OUT+id+".png")==OK,id)

func tap(key):
	for pressed in [true,false]:
		var e := InputEventKey.new()
		e.keycode=key
		e.pressed=pressed
		root.push_input(e,true)

func _initialize():
	if render and not movie:
		change_scene_to_file("res://OpenWorld.tscn")
		await scene_changed
		await wait(8)
		await shot("before")
	var start := Time.get_ticks_usec()
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	w=current_scene
	town=w.get_node("Depth/Rowan")
	h=w.hero
	cam=w.fx.camera
	w.saves.path="user://c91_test.sav"
	await wait(10)
	print("Startup us ",Time.get_ticks_usec()-start," nodes ",get_node_count()," hero ",h.position," spawn ",h.spawn)
	check(h.position==w.town_spawn(),"start")
	await shot("A")
	if photos:
		await arrive(w.town_spawn()+Vector2(107,-83))
		await shot("fountain")
		await arrive(w.town_spawn())
	if movie:
		await tour()
		quit(errors)
		return
	if render:
		tap(KEY_M)
		await wait(4)
		await shot("chart")
		tap(KEY_M)
		for pair in [["B","market"],["C","church"],["D","watch"],["E","house2"],["F","forge"],["G","lab"],["H","player"],["I","gazebo"],["pier","pier"],["shop","store"],["J","post"]]:
			var p:Vector2 = town.entry(pair[1])+Vector2(0,24)
			if pair[0]=="J": p=town.Land.center(town.grid.plan.at(128,206))+Vector2(0,27)
			await arrive(p)
			await shot(pair[0])
	if photos:
		for id in town.buildings:
			var home = town.buildings[id]
			home.door.use(h)
			var distance := 42 if id!="church" else 420
			await arrive(home.position+Vector2(0,-distance))
			await wait(6)
			await shot("inside_"+id)
		print("Photos ",town.buildings.size()," failures ",errors)
		quit(errors)
		return
	for id in town.buildings:
		var b = town.buildings[id]
		await arrive(b.position+Vector2(0,32))
		check(w.get_node("Focus").target==b.door,id+" focus")
		tap(KEY_E)
		await wait(2)
		if id in w.visits.WINDOWS:
			check(not b.door.opened and b.door.blocker.collision_layer==1,id+" private")
			continue
		check(b.door.opened,id+" open")
		Input.action_press("ui_up")
		for i in 48:
			await wait(1)
			if h.position.y<b.position.y-45: break
		Input.action_release("ui_up")
		await wait(12)
		check(b.inside and b.roof.modulate.a==0,id+" inside")
		await shot("inside_"+id)
		Input.action_press("ui_down")
		# Keep the original 34 frames at 24 FPS worth of movement across render rates.
		for tick in roundi(Engine.physics_ticks_per_second * 34.0 / 24.0):
			await physics_frame
		Input.action_release("ui_down")
		await wait(10)
		check(not b.inside and b.roof.modulate.a==1,id+" exit")
	for id in w.dialogue.places:
		var place = w.dialogue.places[id]
		await arrive(place.actor.global_position+Vector2(0,26))
		tap(KEY_E)
		await wait(6)
		check(w.dialogue.active and paused,id)
		if paused:
			w.dialogue.close()
			await wait(10)
	var trades := 0
	w.pack.gold=10000
	for node in get_nodes_in_group("usable"):
		if node.has_meta("shop"):
			await arrive(node.global_position+Vector2(0,25))
			tap(KEY_E)
			await wait(3)
			check(w.menu.visible and w.menu.stock.size()>0,node.caption)
			if not w.menu.stock.is_empty():
				var item = w.menu.stock.front()
				check(w.pack.buy(w.menu.shop,item),node.caption+" purchase")
				check(w.pack.sell(w.pack.find(item),item),node.caption+" sale")
				trades+=1
			w.menu.close()
			await wait(3)
	await arrive(w.town_spawn())
	check(trades==3,"merchant count")
	var d = w.saves.capture(w)
	check(w.saves.valid(d,w),"validate save")
	check(w.saves.write(w),"save")
	var saved = w.saves.read(w.saves.path,w)
	check(saved.get("pos")==w.town_spawn() and saved.get("doors",[]).size()==town.buildings.size()-w.visits.WINDOWS.size(),"read")
	print("Doors ",town.buildings.size()," failures ",errors)
	quit(errors)

func tour():
	for id in ["square","church","watch","house2","forge","store","market","lab","player","gazebo","pier","gate"]:
		var p:Vector2
		if id=="square": p=w.town_spawn()
		elif id=="gate": p=town.Land.center(town.grid.plan.at(128,206))+Vector2(0,110)
		else: p=town.entry(id)
		await arrive(p+Vector2(0,126))
		Input.action_press("ui_up")
		await wait(19)
		Input.action_release("ui_up")
		await wait(10)
		if id in ["church","watch","lab","player"]:
			tap(KEY_E)
			await wait(5)
			Input.action_press("ui_up")
			await wait(95 if id=="church" else 22)
			Input.action_release("ui_up")
			await wait(29)
			check(town.buildings[id].inside,id)
		else:
			Input.action_press("ui_right")
			await wait(24)
			Input.action_release("ui_right")
		await wait(12)
	print("Tour failed ",errors)
