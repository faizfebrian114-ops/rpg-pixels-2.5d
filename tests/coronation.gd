extends "res://tests/crypt_movie.gd"

func finish_route():
	var b = z.boss
	for i in 4200:
		if i%90==0: print(i," ",b.state," ",b.move," ",b.hp," HP ",h.stats.hp," ",h.potions," distance ",h.position.distance_to(b.position))
		if not h.stats.hp: quit(1); return
		if not b.hp: break
		release()
		var target = b
		for m in z.minions:
			if m.stats.hp and h.position.distance_to(m.position)<53: target=m
		var d = target.position-h.position
		if h.stats.hp<=65 and h.potions and h.state==h.State.MOVE:
			key(KEY_Q,true)
			key(KEY_Q,false)
		var warn = b.state in ["strike","wind"] and not b.landed and b.move!="summon"
		if warn and b.move=="slam":
			if b.state=="strike" and h.state==h.State.MOVE and b.MOVES[b.move][1]-b.actor.cursor<1.6:
				key(KEY_SPACE,true)
				key(KEY_SPACE,false)
		elif warn:
			button(b,MOUSE_BUTTON_RIGHT,true)
		else:
			if h.guard: button(b,MOUSE_BUTTON_RIGHT,false)
			if d.length()>46 and b.state not in ["intro","sleep"]:
				if abs(d.x)>15: Input.action_press("ui_right" if d.x>0 else "ui_left")
				if abs(d.y)>15: Input.action_press("ui_down" if d.y>0 else "ui_up")
			elif b.state not in ["wind","intro","sleep"] or target!=b: slash(target)
		await hold(1)
	release()
	button(b,MOUSE_BUTTON_RIGHT,false)
	await hold(108)
	if not z.flags.has("completed"): quit(1);return
	await go(z.pos(52,11))
	await go(z.pos(46,11))
	await go(z.pos(46,9))
	await press(KEY_E)
	await hold(60)
	await go(z.pos(46,11))
	await go(z.pos(59,11))
	await go(z.pos(59,9))
	await hold(45)
	await press(KEY_E)
	await hold(80)
	var saved = arena.saves.read(arena.saves.path,arena)
	if saved.is_empty() or saved.crypt.spot!=null or not saved.crypt.flags.has("claimed") or saved.pos.distance_to(Vector2(1456,1518))>10:
		push_error("Portal autosave failed")
		quit(1)
		return
	print("Verified Rowan save and ",saved.crypt.ground.size()," uncollected pouches")
	print("FINAL ",h.position," ",arena.crypt_flags)
	quit(0 if arena.crypt_flags.has("claimed") and h.position.distance_to(Vector2(1456,1518))<10 else 1)
