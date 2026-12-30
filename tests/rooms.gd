extends SceneTree

const OUT = "res://docs/m81/interiors/"
var w
var hero
var cam
var quick := "--photos" in OS.get_cmdline_user_args()
var visual := DisplayServer.get_name()!="headless"

var final_review := "--final" in OS.get_cmdline_user_args()
var film := "--film" in OS.get_cmdline_user_args()
var frame := 0

func wait(n):
	for i in n:
		await process_frame
		if film:
			await RenderingServer.frame_post_draw
			var img = root.get_texture().get_image()
			if img.get_width()==640: img.resize(1280,768,Image.INTERPOLATE_NEAREST)
			assert(img.save_jpg("user://room%05d.jpg"%frame,0.97)==OK)
			frame += 1

func shot(id):
	if visual and not final_review:
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(OUT+id+".png")==OK)

func tap():
	var e = InputEventKey.new()
	e.keycode = KEY_E
	e.pressed = true
	root.push_input(e,true)
	e.pressed = false
	root.push_input(e,true)

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	w = current_scene
	hero = w.hero
	cam = w.fx.camera
	await wait(8)
	for id in w.dialogue.places:
		var place = w.dialogue.places[id]
		var name = place.person.name.to_lower()
		var h = place.home
		var door = h.global_position
		var actor = place.actor
		hero.position = door+Vector2.DOWN*34
		cam.reset_smoothing()
		await wait(14)
		await shot(name+"_outside")
		assert(w.get_node("Focus").target==h.door)
		tap()
		await wait(5)
		assert(h.door.opened)
		if quick:
			hero.position = actor.global_position+Vector2.DOWN*29
			cam.reset_smoothing()
		else:
			Input.action_press("ui_up")
			for i in 140:
				await wait(1)
				if hero.position.y<=actor.global_position.y+30: break
			Input.action_release("ui_up")
		await wait(18)
		assert(h.inside and h.roof.modulate.a==0 and cam.zoom.x>1.2)
		assert(w.get_node("Focus").target==actor)
		await shot(name)
		if quick:
			if name=="elysia":
				h.set_process(false)
				w.get_node("UI").hide()
				w.get_node("Focus").hide()
				cam.zoom=Vector2.ONE*0.55
				cam.position=door+Vector2(-40,-265)-hero.position
				cam.reset_smoothing()
				await shot("plan")
				cam.position=Vector2.ZERO
				h.set_process(true)
				w.get_node("UI").show()
				w.get_node("Focus").show()
			continue
		for action in place.person.work:
			for i in 260:
				if actor.action==action and actor.phase>1.25: break
				await wait(1)
			print("work ",name,action," ",actor.position)
			assert(actor.action==action and actor.position.distance_to(place.person.stops[place.task])<1)
			await shot(name+str(action))
			await wait(9)
		for i in 160:
			await wait(1)
			if place.state==place.State.GREET: break
		assert(place.state==place.State.GREET)
		await wait(8)
		tap()
		assert(w.dialogue.active and paused)
		if final_review:
			await conversation(name)
		else:
			await wait(12)
			w.dialogue.reveal()
			await wait(27)
		w.dialogue.close()
		await wait(9)
		assert(not paused)
		Input.action_press("ui_down")
		for i in 140:
			await wait(1)
			if hero.position.y>door.y+52: break
		Input.action_release("ui_down")
		await wait(18)
		assert(not h.inside and h.roof.modulate.a==1 and cam.zoom==Vector2.ONE)
		print("PASS ",name," entry, work, interaction, exit")
	print("PASS rooms ",frame)
	quit()

func conversation(id):
	var d = w.dialogue
	for index in 2:
		while not d.waiting: await wait(1)
		await wait(15)
		tap()
	assert(d.choices)
	await wait(20)
	var option := 1 if id=="elysia" else 0
	if visual: d.ui.hover(d.ui.buttons["option"+str(option)].get_center())
	d.cursor = option
	await wait(18)
	tap()
	assert(d.player_turn and d.gain==3)
	await wait(33)
	if not d.waiting: tap()
	tap()
	await wait(26)
	assert(d.ui.toast>0 and d.record.affection==3 and not d.player_turn)
	if visual:
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://docs/m81/final/"+id+".png")==OK)
	await wait(34)
	assert(d.ui.toast==0)
