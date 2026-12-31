extends SceneTree

var checks := 0
var failures := 0
var scene
var model
var render := DisplayServer.get_name()!="headless"

func check(ok,context):
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ",context)

func tap(k):
	for down in [true,false]:
		var e = InputEventKey.new()
		e.keycode = k
		e.pressed = down
		root.push_input(e,true)

func shot(title,frames=18):
	await process_frame
	if render:
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png("res://docs/m95/"+title+".png")==OK,title)
		for i in frames: await process_frame

func _initialize():
	change_scene_to_file("res://tests/housing/HousePreview.tscn")
	await scene_changed
	scene = current_scene
	model = scene.model
	# A review run has its own path and must not overwrite an owner's prototype.
	scene.save_path = "user://housing95_test_%s.dat"%OS.get_process_id()
	await shot("home")
	check(scene.room.get_child_count()>=20,"player furnishings")
	for key in scene.stations:
		var foot = scene.stations[key]
		check(scene.room.get_children().any(func(node): return node is Sprite2D and node.position==foot),key)
	tap(KEY_B)
	tap(KEY_ENTER)
	check(model.chest.count("soup")==1 and model.bag.count("soup")==2,"deposit")
	await shot("chest")
	tap(KEY_TAB)
	tap(KEY_DOWN)
	tap(KEY_DOWN)
	tap(KEY_ENTER)
	check(model.bag.count("soup")==3 and not model.chest.count("soup"),"withdraw")
	tap(KEY_ESCAPE)
	tap(KEY_R)
	await shot("sleep")
	tap(KEY_ENTER)
	check(model.clock.minute==360 and model.regen==1.15,"rest")
	tap(KEY_M)
	await shot("menu")
	for i in 4:
		tap(KEY_ENTER)
		if render:
			for j in 7: await process_frame
		tap(KEY_DOWN)
	check(model.attack==22 and model.stats.maximum==110 and is_equal_approx(model.stats.max_sp,110),"meal stats")
	tap(KEY_ESCAPE)
	tap(KEY_F2)
	var original = model.capture()
	await shot("bonuses")
	tap(KEY_T)
	check(model.stats.hp==88,"tea")
	tap(KEY_F3)
	check(original==model.capture(),"round trip")
	tap(KEY_C)
	await shot("calendar")
	tap(KEY_ESCAPE)
	for i in 3:
		tap(KEY_2+i)
		check(not is_instance_valid(scene.player),"gallery only")
		await shot(["elysia","scarlett","selene"][i],24)
	tap(KEY_1)
	model.clock.jump(60)
	check(model.use("steak") and model.attack==22 and model.until.steak==floori(model.clock.elapsed_minutes)+240,"refresh")
	check(not model.use("steak"),"empty")
	model.clock.jump(60)
	check(not model.until.has("tea") and model.stats.hp==94,"tea expiry")
	model.stats.stamina = 110
	model.clock.jump(60)
	check(model.stats.stamina==100,"bread expiry")
	model.stats.hp = 110
	model.clock.jump(60)
	check(model.stats.hp==100 and model.attack==22,"soup expiry")
	model.clock.jump(60)
	check(model.attack==20 and model.regen==1.15,"steak expiry")
	model.clock.jump(180)
	check(model.until.is_empty() and model.regen==1.0,"rest expiry")
	for i in model.chest.SIZE: model.chest.cells[i]={id="bread",qty=20}
	var before = model.capture()
	check(not model.transfer(true,0) and model.capture()==before,"full storage")
	var bad = before.duplicate(true)
	bad.chest[0].qty=999
	check(not model.restore(bad) and before==model.capture(),"bad stack")
	bad = before.duplicate(true)
	bad.until.tea=99999
	check(not model.restore(bad) and before==model.capture(),"bad expiry")
	for mask in 8:
		check(model.can_visit(bool(mask&1),"Friend" if mask&2 else "Acquaintance",bool(mask&4))==(mask==7),"visit %d"%mask)
	DirAccess.remove_absolute(scene.save_path)
	print("Housing ",checks," checks, ",failures," failures")
	quit(int(failures>0))
