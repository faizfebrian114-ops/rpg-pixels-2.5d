extends "res://tests/journey.gd"

func short_route(): return true

func press(code):
	key(code,true)
	await hold(2)
	key(code,false)
	await hold(5)

func click(index):
	var e = InputEventMouseButton.new()
	e.position = arena.menu.rect(index).get_center()
	e.button_index = MOUSE_BUTTON_RIGHT
	e.pressed = true
	root.push_input(e,true)
	e.pressed = false
	root.push_input(e,true)
	await hold(24)

func shot(id):
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://docs/m6/"+id+".png")!=OK: failed = true

func finish_trip():
	var road = [Vector2(1432,1544),Vector2(1432,1568),Vector2(1392,1608),Vector2(1392,1672),Vector2(988,1672),Vector2(982,1659)]
	for p in road: await leg(p,true)
	await hold(9)
	await press(KEY_E)
	print("Shop ",arena.menu.shop)
	if arena.menu.shop!="Bara":
		failed = true
		return
	await hold(22)
	await shot("merchant")
	await click(h.pack.find("slime_gel"))
	await press(KEY_ENTER)
	await hold(24)
	print("Sale ",h.pack.gold)
	await click(30+arena.menu.stock.find("steel_sword"))
	await press(KEY_ENTER)
	await hold(22)
	await press(KEY_ESCAPE)
	await press(KEY_I)
	await shot("inventory")
	await hold(25)
	if h.pack.find("steel_sword")<0:
		failed = true
		return
	await click(h.pack.find("steel_sword"))
	await click(h.pack.find("leather_armor"))
	await shot("equipment")
	await hold(32)
	await press(KEY_ESCAPE)
	print("Gear ",h.pack.gear," ATK ",h.attack," gold ",h.pack.gold)
	if h.attack!=27 or h.defense!=3 or h.pack.gold!=2: failed = true
	road.reverse()
	for p in road: await leg(p,true)
	await leg(Vector2(1456,1518),true)
	for p in ROUTE: await leg(p,true)
	var prey
	for m in arena.foes:
		if m.spec.kind=="slime" and m.position.distance_to(h.position)<250: prey = m
	if not prey:
		failed = true
		return
	for i in 160:
		if not prey.stats.hp: break
		if h.position.distance_to(prey.position)<45:
			if i%4==0: slash(prey)
		elif i>42: Input.action_press("ui_right")
		await hold(1)
		Input.action_release("ui_right")
	if prey.stats.hp: failed = true
	await leg(prey.position,false)
	await hold(32)
	if h.pack.count("slime_gel")!=1: failed = true
	print("Second hunt ",h.position," loot ",arena.bag," failed ",failed)
