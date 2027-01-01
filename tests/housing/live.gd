extends SceneTree
var w
var town
var h
var model
var errors:=0
var checks:=0
var render:=DisplayServer.get_name()!="headless"
var save_file="user://housing_live_%d.sav"%OS.get_process_id()

func check(ok,label):
	checks+=1
	if not ok:
		print("FAIL ",label)
		errors+=1

func wait(n):
	for i in n: await process_frame

func tap(k):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=k
		e.pressed=down
		root.push_input(e,true)

func shot(id):
	if not render: return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/m95/live/"+id+".png")==OK,id)

func arrive(p):
	h.position=p
	w.fx.camera.reset_smoothing()
	await wait(6)

func bind():
	w=current_scene
	w.saves.path=save_file
	h=w.hero
	town=w.get_node("Depth/Rowan")
	model=w.housing

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	bind()
	await wait(8)
	w.clock.jump(150)
	w.pack.gold=150
	town.counters.inn.use(h)
	for id in ["soup","steak","tea"]:
		check(id in w.menu.stock and w.pack.buy(w.menu.shop,id),"buy "+id)
	w.menu.close()
	var p=town.entry("player")
	await arrive(p+Vector2(0,30))
	tap(KEY_E)
	check(town.buildings.player.door.opened,"enter")
	await arrive(p+Vector2(-29,-63))
	await wait(10)
	await shot("room")
	tap(KEY_E)
	check(paused and w.dial.sleeping,"bed")
	tap(KEY_ENTER)
	check(model.until.has("rest") and w.clock.minute==360,"wake")
	await arrive(p+Vector2(-33,-35))
	tap(KEY_E)
	check(paused and w.household.menu=="Peti","chest")
	tap(KEY_ENTER)
	check(model.chest.count("health_potion")==1 and h.potions==2,"deposit")
	await shot("storage")
	tap(KEY_ESCAPE)
	await arrive(p+Vector2(-9,-89))
	tap(KEY_E)
	check(paused and w.household.menu=="Kalender","calendar")
	tap(KEY_ESCAPE)
	await arrive(p+Vector2(9,-68))
	tap(KEY_E)
	check(paused and w.household.menu=="Meja","table")
	await shot("meals")
	tap(KEY_ENTER)
	tap(KEY_ESCAPE)
	var atk=h.attack
	for id in ["bread","steak","tea"]:
		w.menu.open()
		w.menu.selected=w.pack.find(id)
		w.menu.execute("Gunakan")
		w.menu.close()
	check(model.until.size()==5 and h.attack==roundi(atk*1.1),"all bonuses")
	check(w.pack.equip(w.pack.find("ranger_boots")) and h.stats.max_sp==121,"equipment plus bread")
	h.stats.hp=h.stats.maximum
	h.stats.stamina=h.stats.max_sp
	await wait(3)
	var hover=InputEventMouseMotion.new()
	hover.position=Vector2(69,57)
	root.push_input(hover,true)
	await wait(2)
	check(w.household.hover=="rest","buff tooltip")
	await shot("effects")
	var data=w.saves.capture(w)
	var incompatible=data.duplicate(true)
	incompatible.housing.version=900
	check(not w.saves.valid(incompatible,w),"unknown storage version")
	check(w.saves.valid(data,w) and w.saves.write(w),"buffed save")
	data.housing.remaining.tea=999
	check(not w.saves.valid(data,w),"bad duration")
	data.housing.remaining.tea=120
	data.housing.chest[0].qty=999
	check(not w.saves.valid(data,w),"bad chest")
	check(w.resume_game(false)=="","resume")
	await scene_changed
	bind()
	await wait(6)
	check(model.until.size()==5 and h.stats.hp==h.stats.maximum and h.stats.stamina==h.stats.max_sp,"restored stats")
	check(model.transfer(false,0) and h.potions==3,"restored chest")
	w.enter_crypt()
	await wait(4)
	check(w.interior!=null and model.until.size()==5,"crypt carry")
	h.stats.adjust(-15)
	var hp=h.stats.hp
	w.clock.jump(10)
	check(h.stats.hp==hp+1,"tea in dungeon")
	w.clock.jump(470)
	check(model.until.is_empty() and h.attack==atk and h.stats.max_sp==110,"expiry")
	w.leave_crypt()
	await wait(6)
	for key in ["scarlett","elysia","selene"]:
		var id="heroine_"+key
		var house=town.buildings[key]
		var door=house.door
		check(door.use(h)!="" and not door.opened,"locked "+key)
		await arrive(town.entry("player")+Vector2(0,70))
		# 9.6 uses both affection and trust. Cross the Friend threshold on day three.
		w.bonds.records[id].affection=19- w.bonds.Catalog.PEOPLE[id].options[0][1]
		w.bonds.records[id].trust=4
		for day in 3:
			w.clock.jump(1440-w.clock.minute+600)
			w.dialogue.animated=false
			w.dialogue.begin(id)
			for i in 20:
				if w.dialogue.choices: break
				w.dialogue.advance()
			w.dialogue.choose(0)
			w.dialogue.advance()
			w.dialogue.advance()
			if day==2: check("Mampirlah" in w.dialogue.line[2],"invitation "+key)
			w.dialogue.close()
		check(door.use(h)!="" and not door.opened,"too early")
		var hours=w.visits.WINDOWS[key]
		await wait(3)
		w.clock.jump(hours[0]+10-w.clock.minute)
		await wait(4)
		var resident=w.life.people[id]
		for tick in 600:
			if not resident.walking: break
			await physics_frame
		check(not resident.walking and resident.job[0]=="home","resident arrived "+key)
		await arrive(house.position+Vector2(0,28))
		tap(KEY_E)
		check(door.opened,"invited "+key+" "+w.visits.reason(key))
		if door.opened:
			Input.action_press("ui_up")
			await wait(26)
			Input.action_release("ui_up")
			await wait(8)
			check(house.inside,"inside "+key)
			await shot(key)
			w.clock.jump(hours[1]-w.clock.minute)
			check(not door.opened and h.position.y>house.position.y,"end visit")
	for suffix in ["",".bak"]:
		if FileAccess.file_exists(save_file+suffix): DirAccess.remove_absolute(save_file+suffix)
	print("Housing live ",checks," checks, ",errors," failures")
	quit(errors)
