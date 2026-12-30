extends SceneTree
var d
func wait(n=3):
	for i in n: await RenderingServer.frame_post_draw

func key(k):
	var e = InputEventKey.new()
	e.keycode=k
	e.pressed=true
	root.push_input(e,true)

func shot(id):
	d.portrait.age = 0.65
	await wait(3)
	var image = root.get_texture().get_image()
	assert(image.save_png("res://docs/m81/"+id+".png")==OK)
	print(id," ",image.get_size())

func click(k):
	var p = d.ui.buttons[k].get_center()/2
	var motion = InputEventMouseMotion.new()
	motion.position = p
	root.push_input(motion,true)
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = p
	e.pressed = true
	root.push_input(e,true)
	e.pressed = false
	root.push_input(e,true)

func _initialize():
	change_scene_to_file("res://DialogueReview.tscn")
	await scene_changed
	d = current_scene.dialogue
	await wait(26)
	for n in 3:
		if n>0:
			key(KEY_F4)
			await wait(26)
		assert(d.active and d.person.art==n)
		var id = d.person.name.to_lower()
		d.reveal()
		for i in 3:
			key(KEY_F1+i)
			assert(d.ui.variant==i)
			await shot("ABC"[i]+"_"+id+"_line")
		d.advance()
		d.reveal()
		d.advance()
		assert(d.choices)
		for i in 3:
			key(KEY_F1+i)
			await shot("ABC"[i]+"_"+id)
			assert(d.ui.text.get_line_count()<=3 and d.ui.buttons.size()==9)
		key(KEY_H)
		assert(not d.ui.visible)
		key(KEY_H)
		key(KEY_G)
		await wait()
		assert(d.ui.settings)
		key(KEY_ESCAPE)
		await wait()
		assert(not d.ui.settings and d.active)
		if n==2:
			click("settings")
			await wait()
			var old = d.speed
			click("speed")
			assert(old!=d.speed)
			click("settings")
			await wait()
			click("option1")
		else:
			key(KEY_DOWN)
			key(KEY_ENTER)
		assert(d.player_turn and d.gain>0)
		d.reveal()
		d.advance()
		d.reveal()
		await wait()
	for size in [Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)]:
		root.size = size
		for i in 3:
			key(KEY_F1+i)
			await wait()
			var img = root.get_texture().get_image()
			assert(img.get_height()==size.y and img.get_width()==roundi(size.y*640.0/384))
			assert(d.ui.text.get_line_count()<=3)
		print("scale ",size)
	key(KEY_ESCAPE)
	await wait(12)
	assert(not d.active and not paused)
	print("PASS layouts")
	quit()
