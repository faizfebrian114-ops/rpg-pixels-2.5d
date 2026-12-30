extends "res://tests/combat.gd"
const FILE = "user://crypt_test7.sav"

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await process_frame
	await wait(5)
	arena = current_scene
	h = arena.hero
	var svc = arena.saves
	if "--legacy" in OS.get_cmdline_user_args():
		var old = svc.read("user://restart_m6.sav",arena)
		check(old.get("version")==2 and old.gold==72 and old.hp==66 and old.crypt.flags.is_empty(),"M6 migration")
	arena.saves.path = FILE
	h.position = Vector2(11920,1000)
	arena.fx.camera.reset_smoothing()
	arena.stream.select(h.position)
	while arena.stream.queue: arena.stream.tick(h.position)
	await wait(3)
	var gate = h.position
	h.stats.hp = 75
	h.stats.stamina = 55
	h.stats.delay = 20
	h.pack.equip(h.pack.find("leather_armor"))
	await tap(KEY_E)
	var z = arena.interior
	check(z!=null and h==arena.hero and h.pack.gear.Chest=="leather_armor","gate")
	check(h.stats.hp==75 and h.stats.stamina==55,"vitals")
	check(z.foes.size()==11 and z.traps.size()==8,"population")
	h.position=z.pos(69,75)
	z.use()
	check("iron" in z.gates,"iron locked")
	h.position=z.pos(21,50)
	z.use()
	z.use()
	check(h.pack.gold==16,"one key chest")
	h.position=z.pos(69,75)
	z.use()
	check(not "iron" in z.gates,"key unlock")
	h.position=z.pos(13,85)
	z.use()
	check(not "secret" in z.gates,"hidden room")
	h.position=z.pos(52,56)
	z.use()
	check("shortcut" in z.gates,"shortcut barred")
	h.position=z.pos(52,52)
	z.use()
	check(not "shortcut" in z.gates,"shortcut back")
	h.position=z.pos(52,85)
	z.clock=fposmod(2.0-z.traps[0].position.x*0.01,3.0)
	await wait(9)
	check(h.stats.hp==75,"warning safe")
	await wait(38)
	check(h.stats.hp==75-(18-h.defense),"spikes once")
	h.position=z.pos(52,39)
	await wait(22)
	h.position=z.pos(52,38)
	z.use()
	check(h.spawn==z.pos(52,39) and h.stats.hp==100,"checkpoint")
	h.position=z.pos(52,32)
	z.use()
	check(not "crown" in z.gates,"throne access")
	h.position=z.pos(52,39)
	arena.pouch(z.pos(51,42),{"Gold":7},false)
	check(svc.write(arena),"write crypt")
	arena.resume_game(false)
	await scene_changed
	await wait(4)
	arena=current_scene
	h=arena.hero
	z=arena.interior
	check(z!=null and h.position==z.pos(52,39) and h.spawn==h.position,"load sanctuary")
	check("key" in z.flags and not "iron" in z.gates and h.pack.gold==16,"load chest")
	check(arena.ground_inside().size()==1,"load ground")
	h.position=z.pos(52,101)
	await tap(KEY_E)
	check(not arena.interior and h.position.distance_to(gate)<4 and h.pack.gold==16 and h.defense==3,"return")
	await tap(KEY_E)
	check(arena.interior!=null and arena.ground_inside().size()==1,"reentry")
	DirAccess.remove_absolute(FILE)
	print("Crypt ",count," checks, ",failures," failed")
	arena.interior.score.stop()
	OS.delay_msec(350)
	await wait(5)
	quit(1 if failures else 0)
