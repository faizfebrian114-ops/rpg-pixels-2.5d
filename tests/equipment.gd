extends "res://tests/combat.gd"

func turn_and_guard():
	h.position = Vector2(470,550)
	h.get_node("Camera2D").reset_smoothing()
	await wait(3)
	for i in 8:
		var d := Vector2.DOWN.rotated(-i*PI/4)
		mouse(d,MOUSE_BUTTON_RIGHT)
		await wait(8)
		check(h.state==h.State.BLOCK and h.face.dot(d)>0.999,"guard heading")
		check(h.pose.shield.frame==i and h.raise==1,"shield atlas")
		check((h.pose.shield.position-h.pose.body.position).dot(d)>6,"shield points outward")
		check((h.pose.shield.get_index()>h.pose.body.get_index())==(i in [0,1,6,7]),"depth")
		for degrees in [-180,-90,-61,-60,-30,0,60,61,90,180]:
			check(h.protects(d.rotated(deg_to_rad(degrees)))==(abs(degrees)<=60),"cone %d/%d"%[i,degrees])
	h.protection_degrees = 80
	check(not h.protects(h.face.rotated(PI/4)),"custom guard")
	h.protection_degrees = 120
	Input.action_press("ui_up")
	await wait(3)
	check(h.velocity==Vector2.UP*52 and h.direction_index()==7,"strafe independently")
	Input.action_release("ui_up")
	var before: float = h.stats.stamina
	h.receive(15,h.position+h.face*30)
	check(h.stats.hp==100 and is_equal_approx(before-h.stats.stamina,16),"frontal guard")
	check(h.impact_left>0 and h.pose.shield.self_modulate.r>1,"impact")
	await wait(15)
	check(h.impact_left==0,"impact recovery")
	mouse(Vector2.RIGHT,MOUSE_BUTTON_RIGHT,false)
	await wait(3)
	check(h.state==h.State.MOVE and h.raise>0 and h.raise<1,"lower guard")
	await wait(6)
	check(h.raise==0,"lowered")
	for d in [Vector2.UP,Vector2.LEFT]:
		mouse(Vector2.RIGHT,MOUSE_BUTTON_RIGHT)
		await wait(8)
		var hp: int = h.stats.hp
		h.receive(15,h.position+d*30)
		check(h.stats.hp==hp-15 and h.state==h.State.HURT,"side or rear")
		mouse(Vector2.RIGHT,MOUSE_BUTTON_RIGHT,false)
		await wait(26)

func timeline():
	h.position = Vector2(490,600)
	await wait(4)
	swing(Vector2.RIGHT)
	for j in 3:
		var frames := {}
		var time: Vector3 = h.B.SWINGS[j]
		var start: Vector2 = h.position
		if j==0: await wait(1)
		for n in 40:
			if h.state!=h.State.ATTACK or h.combo!=j: break
			frames[h.pose.phase] = true
			if h.pose.phase==7 and j<2 and not h.buffered: swing(Vector2.RIGHT)
			var striking: bool = h.elapsed>=time.x and h.elapsed<time.x+time.y
			check(h.active==striking,"active window")
			check(h.can_cancel()==(h.elapsed>=time.x+time.y+time.z*0.64),"cancel window")
			check(h.pose.body.frame==j*12+h.pose.phase and h.pose.body.texture==h.pose.EAST,"frame")
			var points: PackedVector2Array = h.pose.trail.points
			if h.active:
				check(points.size()>=2 and h.pose.trail.to_global(points[-1]).distance_to(h.pose.sword.to_global(Vector2(0,-27)))<0.1,"tip")
			else: check(points.is_empty(),"trail cleared")
			await wait(1)
		print("combo ",j+1," poses ",frames.keys()," advance ",h.position.x-start.x)
		check(frames.size()==12,"12 poses")
		check(h.position.x-start.x>5 and h.position.x-start.x<12,"step")
	check(h.state==h.State.MOVE,"combo done")

func inspect():
	change_scene_to_file("res://AttackAnimationPreview.tscn")
	await process_frame
	await wait(3)
	var p = current_scene
	p.playing = false
	for i in 8:
		for mode in 10:
			p.select(mode,i)
			for t in [0.0,0.05,0.1,0.16,0.25,0.31]:
				p.clock = t
				p.sample()
				var pose = p.h.pose
				check(pose.shield.frame==i and p.h.direction_index()==i,"state heading")
				check(pose.shield.visible==(mode not in [0,7]) and pose.sword.visible==pose.shield.visible,"visibility")
				check(pose.sword.position.distance_to(pose.body.position)<26 and pose.shield.position.distance_to(pose.body.position)<24,"grip bounds")
	p.select(3,2)
	await tap(KEY_E)
	check(not p.h.pose.shield.visible and not p.h.pose.sword.visible,"gear")
	await tap(KEY_PERIOD)
	check(is_equal_approx(p.clock,1.0/60),"frame step")
	await tap(KEY_LEFT)
	check(p.direction==3,"rotate")
	await tap(KEY_Z)
	check(p.get_node("Arena").fx.camera.zoom.x==2,"full sector view")
	await tap(KEY_T)
	await tap(KEY_H)
	check(not p.h.pose.show_trail and not p.hitbox,"overlay switches")

func _initialize():
	change_scene_to_file("res://CombatTest.tscn")
	await process_frame
	await wait(4)
	arena = current_scene
	h = arena.hero
	await turn_and_guard()
	await timeline()
	await inspect()
	print("Equipment ",count," checks, ",failures," failed")
	OS.delay_msec(500)
	quit(1 if failures else 0)
