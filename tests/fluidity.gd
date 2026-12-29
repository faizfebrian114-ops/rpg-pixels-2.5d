extends "res://tests/combat.gd"

const B = preload("res://combat/balance.gd")
const OPEN = Vector2(450,600)

func rolls():
	for i in 8:
		var d := Vector2.RIGHT.rotated(i*PI/4)
		h.position = OPEN
		h.stats.stamina = 100
		h.stats.exhausted = false
		h.face = -d
		await wait(2)
		var actions := []
		if d.x>0.5: actions.append("ui_right")
		if d.x< -0.5: actions.append("ui_left")
		if d.y>0.5: actions.append("ui_down")
		if d.y< -0.5: actions.append("ui_up")
		for action in actions: Input.action_press(action)
		h.request("roll")
		for action in actions: Input.action_release(action)
		await wait(1)
		check(h.state==h.State.DODGE and h.face.dot(d)>0.999,"heading")
		check(h.stats.stamina==75 and not h.invulnerable(),"anticipation")
		var poses := {}
		var ticks := 0
		var immune := 0
		var speeds := []
		while h.state==h.State.DODGE and ticks<35:
			ticks += 1
			var body = h.get_node("Body")
			poses[body.frame] = true
			speeds.append(h.velocity.length())
			if h.invulnerable(): immune += 1
			check(h.pose.shadow.frame==body.frame and h.pose.shadow.texture==body.texture,"shadow")
			await wait(1)
		print(i," ticks ",ticks," displacement ",h.position-OPEN," protected ",immune," poses ",poses.size())
		check(ticks==22 and immune==11,"duration")
		check((h.position-OPEN).distance_to(d*88)<0.15,"distance")
		check(speeds.max()>450 and speeds[0]<speeds[4] and speeds.back()<5,"easing")
		check(poses.size()==8 and h.pose.body.texture==h.pose.WALK,"frames and recovery")
	h.position = Vector2(78,520)
	h.face = Vector2.LEFT
	h.stats.stamina = 100
	h.request("roll")
	await wait(24)
	check(absf(h.position.x-39)<1,"wall and fallback facing")
	h.position = OPEN
	h.face = Vector2.RIGHT
	h.request("roll")
	await wait(3)
	check(h.invulnerable(),"tucked")
	await wait(11)
	check(not h.invulnerable(),"landing")
	await wait(4)
	swing(Vector2.UP)
	await wait(6)
	check(h.state==h.State.ATTACK and h.face.y< -0.9,"roll buffer to attack")
	await wait(30)

func windows():
	h.position = OPEN
	h.stats.stamina = 100
	swing(Vector2.RIGHT)
	await wait(3)
	h.request("roll")
	await wait(13)
	check(h.state==h.State.ATTACK and not h.can_cancel() and h.queued=="","early request expired")
	await wait(12)
	check(h.state==h.State.MOVE and h.stats.stamina==100,"no cancelled windup")
	swing(Vector2.RIGHT)
	await wait(10)
	swing(Vector2.RIGHT)
	await wait(20)
	check(h.combo==1 and h.state==h.State.ATTACK,"second attack")
	await wait(13)
	check(not h.can_cancel(),"locked early recovery")
	h.request("roll")
	await wait(2)
	check(h.state==h.State.ATTACK,"pending cancel")
	await wait(5)
	check(h.state==h.State.DODGE and h.elapsed<0.07,"late recovery cancel")
	Input.action_press("ui_down")
	await wait(24)
	check(h.velocity.y>100,"roll to movement")
	Input.action_release("ui_down")
	mouse(Vector2.RIGHT,MOUSE_BUTTON_RIGHT)
	await wait(3)
	check(h.state==h.State.BLOCK,"guard")
	swing(Vector2.LEFT)
	await wait(2)
	check(h.state==h.State.ATTACK and h.face.x<0,"counterattack")
	mouse(Vector2.RIGHT,MOUSE_BUTTON_RIGHT,false)
	await wait(27)
	h.receive(10,h.position-Vector2.RIGHT)
	await wait(17)
	h.request("roll")
	await wait(6)
	check(h.state==h.State.DODGE,"hurt buffer")
	await wait(25)
	h.stats.stamina = 10
	h.request("roll")
	await wait(4)
	check(h.state==h.State.MOVE,"low stamina")
	await tap(KEY_F3)
	check(arena.hud.debug_enabled,"overlay")
	await tap(KEY_F3)

func enemy_frames(foe):
	h.position = foe.home+Vector2(34,0)
	foe.position = foe.home
	foe.enter(foe.State.IDLE)
	var warning := {}
	var hits := {}
	var recovery := {}
	for tick in 77:
		await wait(1)
		if foe.state==foe.State.ATTACK:
			if foe.telegraph.visible: warning[foe.body.frame] = true
			elif foe.age<foe.spec.timing.x+foe.spec.timing.y: hits[foe.body.frame] = true
			else: recovery[foe.body.frame] = true
	print(foe.kind," wind-up ",warning.keys()," active ",hits.keys()," recovery ",recovery.keys())
	check(not warning.is_empty() and hits.size()>=2 and recovery.size()>=2,"enemy phase "+foe.kind)
	h.position = OPEN
	await wait(36)

func _initialize():
	change_scene_to_file("res://CombatTest.tscn")
	await process_frame
	await wait(4)
	arena = current_scene
	h = arena.hero
	await rolls()
	await windows()
	await enemy_frames(arena.foes[1])
	await enemy_frames(arena.foes[2])
	if DisplayServer.get_name()=="headless": OS.delay_msec(500) # Finish audio callbacks in accelerated runs.
	print(count," checks, ",failures," failed")
	quit(1 if failures else 0)
