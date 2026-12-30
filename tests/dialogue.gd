extends SceneTree
const FILE = "user://m8_dialogue_test.sav"
const OUT = "res://docs/m8final/"
var w
var d
var movie := false
var frame := 0
var visual := false

func bind():
	w = current_scene
	d = w.dialogue
	w.saves.path = FILE

func wait(ticks:int):
	for i in ticks:
		await process_frame
		if movie:
			await RenderingServer.frame_post_draw
			var img = root.get_texture().get_image()
			if img.get_width()==640:
				img.resize(1280,768,Image.INTERPOLATE_NEAREST)
			assert(img.save_jpg("user://vn%05d.jpg"%frame,0.97)==OK)
			frame += 1

func shot(key):
	if not visual: return
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	print(key," ",img.get_size())
	assert(img.save_png(OUT+key+".png")==OK)

func key(code):
	for pressed in [true,false]:
		var e = InputEventKey.new()
		e.keycode=code
		e.pressed=pressed
		root.push_input(e,true)

func click(p):
	var e = InputEventMouseButton.new()
	e.position = p
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	root.push_input(e,true)
	e.pressed = false
	root.push_input(e,true)

func _initialize():
	movie = "--film" in OS.get_cmdline_user_args()
	visual = DisplayServer.get_name()!="headless"
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	bind()
	await wait(6)
	if movie:
		var data = w.saves.read("user://expedition_test.sav",w)
		assert(data.get("crypt",{}).get("flags",{}).has("claimed"))
		w.saves.apply(w,data)
		await wait(18)
	else:
		var baseline = w.saves.capture(w)
		baseline.erase("relationships")
		assert(w.saves.valid(baseline,w))
		w.bonds.restore({})
		assert(not w.bonds.records.heroine_elysia.met)
		baseline.relationships = w.bonds.records.duplicate(true)
		baseline.relationships.heroine_elysia.affection = 101
		assert(not w.saves.valid(baseline,w))
	key(KEY_M)
	await wait(12)
	await shot("map")
	key(KEY_M)
	await wait(4)
	for id in d.places:
		var place = d.places[id]
		var n = place.person.art
		var door = place.home.position
		w.hero.position = door+Vector2.DOWN*34
		w.fx.camera.reset_smoothing()
		await wait(12)
		assert(w.get_node("Focus").target==place.home.door)
		key(KEY_E)
		await wait(3)
		assert(place.home.door.opened)
		Input.action_press("ui_up")
		for j in 170:
			await wait(1)
			if w.hero.position.y<place.actor.global_position.y+28: break
		Input.action_release("ui_up")
		await wait(16)
		print("Inside ",id," ",w.hero.position," ",w.get_node("Focus").target)
		assert(place.home.inside and w.get_node("Focus").target==place.actor)
		assert(d.sound.beds[id].playing and d.sound.beds[id].volume_linear>0.08)
		await shot(id+"_room")
		var start = Time.get_ticks_usec()
		key(KEY_E)
		print("open CPU us ",Time.get_ticks_usec()-start)
		assert(d.active and paused and d.line[0]=="first" and not d.waiting)
		var p = w.hero.position
		key(KEY_I)
		key(KEY_M)
		Input.action_press("ui_right")
		await wait(5)
		Input.action_release("ui_right")
		assert(not w.menu.visible and not w.chart.visible and p==w.hero.position)
		await wait(46 if movie else 8)
		if not d.waiting: key(KEY_ENTER)
		await wait(3)
		await shot(id)
		key(KEY_E)
		assert(d.line[0]==(("relic" if n==2 else "after") if movie else "before"))
		await wait(48 if movie else 4)
		if not d.waiting: key(KEY_E)
		key(KEY_E)
		await wait(30 if movie else 3)
		assert(d.choices)
		await shot(id+"_choice")
		if n==0:
			key(KEY_H)
			assert(d.hidden)
			key(KEY_H)
			click(d.ui.buttons.option1.get_center()/2)
		else:
			key(KEY_1)
		assert(d.gain==3 and not d.choices)
		assert(d.player_turn and d.ui.toast==0)
		await wait(24 if movie else 2)
		d.reveal()
		key(KEY_E)
		assert(not d.player_turn and d.ui.toast>0)
		assert(d.portrait.emotion==d.person.options[d.record.events.first_choice][2])
		assert(d.sound.beds[id].volume_linear<0.08)
		await wait(52 if movie else 6)
		if not d.waiting: key(KEY_E)
		await wait(3)
		await shot(id+"_result")
		if n==2:
			key(KEY_L)
			await wait(18)
			await shot("history")
			key(KEY_L)
		key(KEY_E)
		await wait(9)
		assert(not paused and not d.active and not w.hero.queued and not d.portrait.is_processing())
		Input.action_press("ui_down")
		for j in 170:
			await wait(1)
			if w.hero.position.y>door.y+24: break
		assert(not place.home.inside)
		Input.action_release("ui_down")
		assert(w.hero.position.y>p.y+4)
		await wait(4)
	key(KEY_I)
	await wait(6)
	assert(w.menu.visible)
	w.menu.execute("Simpan")
	assert(w.menu.note=="Permainan disimpan.")
	await wait(23)
	await shot("save")
	w.menu.execute("Muat")
	await wait(12)
	w.menu.execute("Ya")
	await scene_changed
	bind()
	await wait(15)
	for r in w.bonds.records.values():
		assert(r.met and r.affection==3 and r.trust==1)
	var spot = d.places.heroine_selene
	w.hero.position = spot.actor.global_position+Vector2.DOWN*24
	w.fx.camera.reset_smoothing()
	await wait(12)
	key(KEY_E)
	assert(d.line[0]=="warm")
	await wait(30 if movie else 5)
	d.reveal()
	await shot("loaded")
	while not d.choices:
		d.advance()
		if not d.choices: d.reveal()
	d.choose(1)
	assert(d.record.affection==3 and d.gain==0)
	d.reveal()
	d.advance()
	assert(d.ui.toast==0 and not d.player_turn)
	key(KEY_ESCAPE)
	await wait(10)
	assert(not paused)
	Input.action_press("ui_down")
	await wait(34)
	Input.action_release("ui_down")
	assert(not spot.home.inside)
	await wait(8)
	print("PASS three visits, branches, freeze, player return, save, reload, one-time rewards, frames ",frame)
	# Fixed FPS may finish before the audio thread has mixed the last voice.
	d.sound.set_process(false)
	for player in d.sound.get_children(): player.stop()
	await process_frame
	OS.delay_msec(120)
	quit()
