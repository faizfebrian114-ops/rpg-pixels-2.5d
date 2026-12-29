# Drive one continuous gameplay take with synthetic keyboard and mouse input at 30 fps.
extends SceneTree
var h
var arena

func key(code: Key, press: bool):
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = press
	Input.parse_input_event(e)

func button(foe, which: MouseButton, pressed: bool):
	var e := InputEventMouseButton.new()
	e.button_index = which
	e.pressed = pressed
	e.position = h.get_global_transform_with_canvas().origin+Vector2(0,-18)+h.position.direction_to(foe.position)*120
	root.push_input(e,true)

func slash(foe):
	button(foe,MOUSE_BUTTON_LEFT,true)
	button(foe,MOUSE_BUTTON_LEFT,false)

func walk(p: Vector2, sprint: bool):
	key(KEY_SHIFT,sprint)
	for frame in 150:
		var delta: Vector2 = p-h.position
		for action in ["ui_left","ui_right","ui_up","ui_down"]: Input.action_release(action)
		if delta.length()<7: break
		if absf(delta.x)>4: Input.action_press("ui_right" if delta.x>0 else "ui_left")
		if absf(delta.y)>4: Input.action_press("ui_down" if delta.y>0 else "ui_up")
		await process_frame
	for action in ["ui_left","ui_right","ui_up","ui_down"]: Input.action_release(action)
	key(KEY_SHIFT,false)
	print("route ",h.position)

func hold(n: int):
	for i in n: await process_frame

func fight(foe):
	var blocked := false
	for i in 135:
		if foe.stats.hp==0: break
		if not blocked and foe.state==foe.State.ATTACK:
			button(foe,MOUSE_BUTTON_RIGHT,true)
			while foe.state==foe.State.ATTACK and foe.age<foe.spec.timing.x+foe.spec.timing.y:
				await process_frame
			button(foe,MOUSE_BUTTON_RIGHT,false)
			blocked = true
		if foe.position.distance_to(h.position)<50: slash(foe)
		await process_frame
	print("Fight ",foe.kind," hp ",foe.stats.hp," player ",h.stats.hp)

func _initialize():
	change_scene_to_file("res://CombatTest.tscn")
	await hold(3)
	arena = current_scene
	h = arena.hero
	await hold(9)
	await walk(Vector2(402,484),false)
	for i in 3:
		slash(arena.foes[0])
		await hold(13)
	await hold(17)
	await walk(Vector2(464,526),false)
	await walk(Vector2(789,475),true)
	await fight(arena.foes[1])
	await walk(Vector2(963,495),true)
	Input.action_press("ui_right")
	key(KEY_SPACE,true)
	await hold(2)
	key(KEY_SPACE,false)
	await hold(11)
	Input.action_release("ui_right")
	await walk(Vector2(1130,593),false)
	await fight(arena.foes[2])
	await hold(24)
	if DisplayServer.get_name()=="headless": OS.delay_msec(500) # Let the real-time mixer drain in accelerated tests.
	quit()
