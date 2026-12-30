extends "res://tests/journey.gd"
var z
func press(code):
	key(code,true)
	await hold(2)
	key(code,false)
	await hold(4)

func release():
	for a in ["ui_up","ui_down","ui_left","ui_right"]: Input.action_release(a)

func go(p,combat=false):
	key(KEY_SHIFT,true)
	for i in 850:
		release()
		var d = p-h.position
		if h.stats.hp<=0: break
		if d.length()<8: break
		if combat:
			var victim
			for m in z.foes:
				if m.stats.hp and h.position.distance_to(m.position)<48 and h.weapon.clear_line(m.position): victim=m
			if victim:
				if i%3==0: slash(victim)
				await hold(1)
				continue
		if abs(d.x)>4 and abs(d.x)>abs(d.y)*0.37: Input.action_press("ui_right" if d.x>0 else "ui_left")
		if abs(d.y)>4 and abs(d.y)>abs(d.x)*0.37: Input.action_press("ui_down" if d.y>0 else "ui_up")
		if i%30==0 and h.stats.hp<65 and h.potions:
			key(KEY_Q,true)
			key(KEY_Q,false)
		await hold(1)
	release()
	key(KEY_SHIFT,false)
	print("Go ",p," at ",h.position," HP ",h.stats.hp)
	if p.distance_to(h.position)>10:
		failed=true
		quit(1)
		await hold(5)

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await hold(8)
	arena=current_scene
	arena.saves.path = "user://expedition_test.sav"
	h=arena.hero
	if "--gate" in OS.get_cmdline_user_args():
		h.position=Vector2(11920,1000)
		arena.fx.camera.reset_smoothing()
		await hold(90)
	else:
		for point in ROUTE: await leg(point,true)
		for j in range(1,arena.Atlas.ROADS[0].size()):
			var p=arena.Atlas.center(arena.Atlas.ROADS[0][j])
			if j>=10: await go(h.position+Vector2(210,0))
			if j>=9:
				var mid = p-Vector2(210,0)
				var origin = h.position
				for k in 8: await go(origin.lerp(mid,(k+1.0)/8))
			var start=h.position
			var n=ceili(start.distance_to(p)/95)
			for k in n: await go(start.lerp(p,(k+1.0)/n))
		await go(Vector2(11920,1000))
	await press(KEY_E)
	z=arena.interior
	if not z: quit(1);return
	await hold(35)
	await press(KEY_M)
	await hold(55)
	await press(KEY_M)
	for a in [[47,95,1],[52,95],[52,75],[36,75],[21,75],[12,74],[12,53],[21,53],[21,50,1],[27,51],[27,66],[29,69],[29,75],[52,75],[69,75,1],[87,75],[87,73],[87,55],[85,53],[85,51],[68,51],[68,46,1],[68,39],[52,39],[52,38,1],[54,38],[54,35],[52,32,1],[52,16],[52,12]]:
		await go(z.pos(a[0],a[1]),true)
		if a.size()==3:
			await press(KEY_E)
			print("flags ",arena.crypt_flags)
			await hold(16)
	await finish_route()

func finish_route():
	await hold(45)
	print("End ",arena.crypt_flags)
	z.score.stop()
	z.sfx.stop()
	OS.delay_msec(650)
	await hold(6)
	quit(1 if failed or not arena.crypt_flags.has("crown") else 0)
