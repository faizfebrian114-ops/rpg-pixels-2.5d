extends SceneTree

var count := 0
var failures := 0
var arena
var h
var dummy
var bone
var wolf

func check(ok: bool, title: String):
	count += 1
	if not ok:
		failures += 1
		push_error(title)

func wait(n: int):
	for i in n: await physics_frame

func key(code: Key, pressed: bool):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await wait(2)

func tap(code: Key):
	await key(code,true)
	await key(code,false)

func mouse(d: Vector2, button := MOUSE_BUTTON_LEFT, down := true):
	var e := InputEventMouseButton.new()
	e.position = h.get_global_transform_with_canvas().origin+Vector2(0,-18)+d*90
	e.button_index = button
	e.pressed = down
	root.push_input(e,true)

func swing(d: Vector2):
	mouse(d)
	mouse(d,MOUSE_BUTTON_LEFT,false)

func gate_test():
	var village = current_scene
	var actor = village.get_node("Depth/Player")
	actor.position = Vector2(2448,1636)
	await wait(3)
	check(village.get_node("ForestGate").visible,"portal marker")
	await tap(KEY_E)
	await wait(3)
	check(current_scene!=village and not village.visible,"portal")
	arena = current_scene
	h = arena.hero
	dummy = arena.foes[0]
	bone = arena.foes[1]
	wolf = arena.foes[2]
	check(not village.get_node("ForestGate").visible and arena.hud.visible,"HUD")

func combos():
	for i in 8:
		var dir := Vector2.RIGHT.rotated(i*PI/4)
		h.position = dummy.position-dir*38
		dummy.stats.hp = 200
		await wait(3)
		swing(dir)
		await wait(4)
		check(h.face.dot(dir)>0.99 and dummy.stats.hp==200,"windup and direction "+str(i))
		await wait(14)
		check(dummy.stats.hp==180 and h.weapon.struck.size()==1,"single damage "+str(i))
		await wait(18)
		check(h.state==h.State.MOVE,"recovery")
	h.position = dummy.position-Vector2(45,0)
	dummy.stats.hp = 200
	await wait(2)
	swing(Vector2.RIGHT)
	for i in 3:
		# Press in active frames, before the 120 ms buffer can reach cancel.
		await wait([7,6,10][i])
		check(h.state==h.State.ATTACK and h.combo==i,"combo "+str(i))
		swing(Vector2.RIGHT)
		await tap(KEY_SPACE)
		check(h.state==h.State.ATTACK,"no dodge cancel")
		var ticks := 0
		while h.state==h.State.ATTACK and h.combo==i and ticks<60:
			await wait(1)
			ticks+=1
	check(h.state==h.State.MOVE and dummy.stats.hp==140,"combo cap and damage")
	h.position = Vector2(330,580)
	await wait(4)

func player_test():
	await key(KEY_D,true)
	check(h.velocity.x==121,"walk")
	await key(KEY_SHIFT,true)
	check(h.velocity.x==205 and h.stats.stamina<100,"sprint")
	await key(KEY_D,false)
	await key(KEY_SHIFT,false)
	h.stats.stamina = 100
	await tap(KEY_SPACE)
	check(h.state==h.State.DODGE and h.stats.stamina==75,"dodge cost")
	h.receive(10,h.position-Vector2.RIGHT)
	check(h.stats.hp==100,"roll i-frames")
	await wait(11)
	h.receive(10,h.position-Vector2.RIGHT)
	check(h.stats.hp==90 and h.state==h.State.HURT,"roll vulnerable tail")
	await wait(28)
	mouse(Vector2.RIGHT,MOUSE_BUTTON_RIGHT)
	await wait(3)
	var before: float = h.stats.stamina
	h.receive(15,h.position+Vector2.RIGHT)
	check(h.stats.hp==90 and h.stats.stamina<=before-16,"shield")
	await wait(7)
	h.receive(15,h.position-Vector2.RIGHT)
	check(h.stats.hp==75,"back bypasses guard")
	mouse(Vector2.RIGHT,MOUSE_BUTTON_RIGHT,false)
	await wait(32)
	h.stats.stamina = 2
	mouse(Vector2.RIGHT,MOUSE_BUTTON_RIGHT)
	await wait(18)
	check(h.stats.exhausted and h.state==h.State.MOVE,"guard exhaustion")
	mouse(Vector2.RIGHT,MOUSE_BUTTON_RIGHT,false)
	await tap(KEY_SPACE)
	check(h.state==h.State.MOVE,"deny dodge")
	await wait(100)
	check(h.stats.stamina>30 and not h.stats.exhausted,"regen")
	h.stats.adjust(-30)
	await tap(KEY_Q)
	check(h.stats.hp==85 and h.potions==2,"potion")
	h.receive(100,h.position-Vector2.RIGHT)
	check(h.state==h.State.DEATH,"death")
	await wait(120)
	check(h.position==h.spawn and h.stats.hp==100 and h.stats.stamina==100,"respawn")
	await tap(KEY_ESCAPE)
	check(paused,"pause")
	await tap(KEY_C)
	check(not arena.fx.shaking,"shake toggle")
	await tap(KEY_ESCAPE)
	check(not paused,"resume")

func ai_test():
	var fence := Vector2(700,428)
	bone.position = fence-Vector2(0,20)
	h.position = fence+Vector2(0,20)
	await wait(2)
	check(not bone.weapon.clear_line(h.position),"wall visibility")
	bone.weapon.begin()
	bone.weapon.sample(Vector2.DOWN,39,15)
	check(h.stats.hp==100,"sword blocked by wall")
	var routed := false
	var warned := false
	for i in 230:
		await wait(1)
		if bone.position.x<636: routed = true
		if bone.telegraph.visible: warned = true
		if h.stats.hp<100: break
	check(routed,"detour "+str(bone.position))
	check(warned and h.stats.hp==85,"skeleton attack "+str(bone.position))
	h.position = h.spawn
	await wait(80)
	check(bone.state in [bone.State.RETURN,bone.State.PATROL,bone.State.IDLE],"leash")
	await wait(180)
	check(bone.position.distance_to(bone.home)<60,"return home")
	h.position = bone.position-Vector2(33,0)
	for i in 3:
		swing(Vector2.RIGHT)
		await wait(32)
	check(bone.state==bone.State.DEATH and bone.stats.hp==0,"skeleton death hp="+str(bone.stats.hp))
	h.position = wolf.home-Vector2(82,0)
	var initial: int = h.stats.hp
	var lunged := false
	for i in 95:
		await wait(1)
		if wolf.velocity.length()>300: lunged = true
	check(lunged and h.stats.hp==initial-10,"wolf pounce recovery")
	await wait(5)
	for i in 2:
		h.position = wolf.position-Vector2(36,0)
		swing(Vector2.RIGHT)
		await wait(34)
	check(wolf.stats.hp==0,"wolf death")

func _initialize():
	change_scene_to_file("res://PlayableVillage.tscn")
	await process_frame
	await wait(4)
	await gate_test()
	await combos()
	await player_test()
	await ai_test()
	h.position = arena.GATE
	await process_frame
	await process_frame
	await tap(KEY_E)
	await wait(4)
	check(current_scene.name=="Rowan" and current_scene.visible,"exit")
	print("Combat: ",count," checks, ",failures," failed")
	# Fixed FPS tests can finish before the audio thread drains.
	OS.delay_msec(500)
	quit(1 if failures else 0)
